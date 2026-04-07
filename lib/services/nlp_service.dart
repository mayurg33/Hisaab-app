import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/transaction.dart';
import '../models/debt.dart';

abstract class NLPService {
  Future<Map<String, dynamic>?> parse(String text, {bool isHindi = false});
}

class LocalNLPService implements NLPService {
  @override
  Future<Map<String, dynamic>?> parse(String text, {bool isHindi = false}) async {
    final processedText = _preprocessText(text);
    print('LocalNLP: Parsing text -> "$processedText" (original: "$text")');
    final lowerText = processedText.toLowerCase();
    
    // Improved Amount extraction (handles decimals, commas, and spaces from word-to-digit conversion)
    final amountRegex = RegExp(r'(\d+[\d\s,.]*)');
    final match = amountRegex.firstMatch(lowerText);
    if (match == null) {
      print('LocalNLP: No digits found in text.');
      return null;
    }
    
    String amountStr = match.group(1)!.replaceAll(',', '').replaceAll(' ', '');
    final double? amount = double.tryParse(amountStr);
    if (amount == null) {
      print('LocalNLP: Failed to parse amount string: $amountStr');
      return null;
    }

    // Transaction Logic (Income/Expense)
    bool isExpense = lowerText.contains('spent') || 
                     lowerText.contains('paid') || 
                     lowerText.contains('bought') ||
                     lowerText.contains('gave') ||
                     lowerText.contains('kharch') || 
                     lowerText.contains('kharcha') ||
                     lowerText.contains('खर्च') || 
                     lowerText.contains('दिए');
                     
    bool isIncome = lowerText.contains('received') || 
                    lowerText.contains('earned') || 
                    lowerText.contains('got') ||
                    lowerText.contains('mil gaye') ||
                    lowerText.contains('mile') ||
                    lowerText.contains('कमाए') ||
                    lowerText.contains('मिले');

    if (isExpense) {
      final res = {
        'type': 'transaction',
        'subType': 'expense',
        'amount': amount,
        'title': _extractCategory(lowerText),
        'response': isHindi ? 'खर्च जोड़ दिया गया है' : 'Added to expenses',
      };
      print('LocalNLP: Matched Expense -> $res');
      return res;
    } else if (isIncome) {
      final res = {
        'type': 'transaction',
        'subType': 'income',
        'amount': amount,
        'title': _extractCategory(lowerText),
        'response': isHindi ? 'कमाई जोड़ दी गई है' : 'Added to income',
      };
      print('LocalNLP: Matched Income -> $res');
      return res;
    }

    // Debt Logic (Borrow/Lent/Return)
    bool isLent = lowerText.contains('lent') || 
                  lowerText.contains('diya') || 
                  lowerText.contains('diye') || 
                  lowerText.contains('udhaar diya') || 
                  lowerText.contains('उधार दिया');
                  
    bool isOwed = lowerText.contains('borrowed') || 
                  lowerText.contains('udhaar liya') || 
                  lowerText.contains('liya') ||
                  lowerText.contains('liye') ||
                  lowerText.contains('owed') || 
                  lowerText.contains('उधार लिया') ||
                  lowerText.contains('dena hai');

    bool isReturned = lowerText.contains('returned') || 
                      lowerText.contains('repaid') || 
                      lowerText.contains('wapas') ||
                      lowerText.contains('waapas') ||
                      lowerText.contains('lautaya') ||
                      lowerText.contains('वापस');

    if (isReturned) {
      final res = {
        'type': 'debt',
        'subType': 'repaid',
        'amount': amount,
        'person': _extractPerson(lowerText),
        'response': isHindi ? 'उधार की वापसी जोड़ दी गई है' : 'Partial repayment recorded',
      };
      print('LocalNLP: Matched Repayment -> $res');
      return res;
    } else if (isLent) {
      final res = {
        'type': 'debt',
        'subType': 'lent',
        'amount': amount,
        'person': _extractPerson(lowerText),
        'response': isHindi ? 'उधार (लेना) जोड़ दिया गया है' : 'Lent entry added',
      };
      print('LocalNLP: Matched Lent -> $res');
      return res;
    } else if (isOwed) {
      final res = {
        'type': 'debt',
        'subType': 'owed',
        'amount': amount,
        'person': _extractPerson(lowerText),
        'response': isHindi ? 'उधार (देना) जोड़ दिया गया है' : 'Owed entry added',
      };
      print('LocalNLP: Matched Owed -> $res');
      return res;
    }

    print('LocalNLP: No intent matches found.');
    return null;
  }

  String _preprocessText(String text) {
    var result = text.toLowerCase();
    // Basic word-to-digit conversion
    final map = {
      'zero': '0', 'one': '1', 'two': '2', 'three': '3', 'four': '4',
      'five': '5', 'six': '6', 'seven': '7', 'eight': '8', 'nine': '9',
      'ten': '10', 'hundred': '00', 'thousand': '000',
      'एक': '1', 'दो': '2', 'तीन': '3', 'चार': '4', 'पाँच': '5',
      'छह': '6', 'सात': '7', 'आठ': '8', 'नौ': '9', 'दस': '10',
    };
    
    map.forEach((word, digit) {
      result = result.replaceAll(word, digit);
    });
    return result;
  }

  String _extractCategory(String text) {
    if (text.contains('seeds') || text.contains('बीज')) return 'Seeds';
    if (text.contains('fertilizer') || text.contains('खाद')) return 'Fertilizer';
    if (text.contains('wheat') || text.contains('गेहूं')) return 'Wheat';
    if (text.contains('diesel') || text.contains('डीजल')) return 'Diesel';
    return 'General';
  }

  String _extractPerson(String text) {
    print('LocalNLP: Extracting person from -> "$text"');
    final words = text.split(' ');
    
    // English: "to Rajesh", "from Suresh", "by Mahesh"
    // Hindi: "Rajesh ko", "Suresh se", "Mahesh ne"
    
    int toIdx = words.indexOf('to');
    if (toIdx != -1 && toIdx + 1 < words.length) return words[toIdx + 1].capitalize();
    
    int fromIdx = words.indexOf('from');
    if (fromIdx != -1 && fromIdx + 1 < words.length) return words[fromIdx + 1].capitalize();
    
    int byIdx = words.indexOf('by');
    if (byIdx != -1 && byIdx + 1 < words.length) return words[byIdx + 1].capitalize();

    int koIdx = words.indexOf('ko');
    if (koIdx != -1 && koIdx > 0) return words[koIdx - 1].capitalize();

    int seIdx = words.indexOf('se');
    if (seIdx != -1 && seIdx > 0) return words[seIdx - 1].capitalize();

    int neIdx = words.indexOf('ne');
    if (neIdx != -1 && neIdx > 0) return words[neIdx - 1].capitalize();

    return 'Unknown';
  }
}

class LLMNLPService implements NLPService {
  final String apiKey;
  late final GenerativeModel _model;

  LLMNLPService(this.apiKey) {
    _model = GenerativeModel(model: 'gemini-2.5-flash-lite', apiKey: apiKey);
  }

  @override
  Future<Map<String, dynamic>?> parse(String text, {bool isHindi = false}) async {
    print('LLMNLP: Starting parse (Lite) for -> "$text"');
    const prompt = """
    Extract financial data to JSON.
    subTypes: "income", "expense" (transaction) OR "lent", "owed", "repaid", "returned" (debt)
    Fields: type, subType, amount, title, person, response.
    """;

    try {
      final content = [Content.text(prompt + text)];
      final response = await _model.generateContent(content).timeout(const Duration(seconds: 20));
      
      String? textResponse = response.text;
      if (textResponse == null) return null;

      // Robust JSON extraction using Regex
      final jsonRegex = RegExp(r'\{[\s\S]*\}');
      final match = jsonRegex.firstMatch(textResponse);
      
      if (match != null) {
        final jsonStr = match.group(0)!;
        print('LLMNLP: Extracted JSON: $jsonStr');
        final data = jsonDecode(jsonStr);
        if (data is Map<String, dynamic>) {
          data['isAI'] = true;
        }
        return data;
      }
      
      print('LLMNLP: No JSON block found in response: $textResponse');
      return null;
    } catch (e) {
      print('LLMNLP Error: $e');
      return null;
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    if (this.isEmpty) return this;
    return "${this[0].toUpperCase()}${this.substring(1)}";
  }
}

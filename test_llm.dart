import 'dart:io';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:my_first_app/services/nlp_service.dart';

void main() async {
  final apiKey = 'YOUR_API_KEY';
  final textToTest = "Spent 500 on seeds for the farm";
  
  print('Testing Gemini 2.0 Flash with text: "$textToTest"');
  print('Using API Key: ${apiKey.substring(0, 5)}...');

  final modelsToTest = ['gemini-2.0-flash', 'gemini-2.0-flash-lite', 'gemini-2.5-flash', 'gemini-2.5-flash-lite'];
  
  for (var modelName in modelsToTest) {
    print('\n--- Testing Model: $modelName ---');
    final service = LLMNLPService(apiKey);
    // Directly override the model name for testing
    // To do this we might need to modify LLMNLPService to accept a model name
    // But for a quick test, let's just make a direct call inside here
    final model = GenerativeModel(model: modelName, apiKey: apiKey);
    
    try {
      final content = [Content.text("Return exactly {'test': true} as JSON")];
      final response = await model.generateContent(content).timeout(const Duration(seconds: 10));
      print('✅ $modelName SUCCESS!');
      print('Response: ${response.text}');
    } catch (e) {
      print('❌ $modelName FAILED: $e');
    }
  }
}

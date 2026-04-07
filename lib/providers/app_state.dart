import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/transaction.dart';
import '../models/debt.dart';

class AppState extends ChangeNotifier {
  bool _isHindi = false;
  bool get isHindi => _isHindi;

  double _openingBalance = 0;
  double get openingBalance => _openingBalance;

  String? _geminiApiKey = const String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
  String? get geminiApiKey => _geminiApiKey?.isEmpty ?? true ? null : _geminiApiKey;

  AppState() {
    _loadData();
  }

  void setApiKey(String key) {
    _geminiApiKey = key;
    _saveData();
    notifyListeners();
  }

  void setOpeningBalance(double amount) {
    _openingBalance = amount;
    _saveData();
    notifyListeners();
  }

  List<Transaction> _transactions = [];
  List<Debt> _debts = [];

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    _isHindi = prefs.getBool('isHindi') ?? false;
    _openingBalance = prefs.getDouble('openingBalance') ?? 0.0;
    
    final tData = prefs.getStringList('transactions');
    if (tData != null) {
      _transactions = tData.map((e) => Transaction.fromMap(jsonDecode(e))).toList();
    }
    
    final dData = prefs.getStringList('debts');
    if (dData != null) {
      _debts = dData.map((e) => Debt.fromMap(jsonDecode(e))).toList();
    }
    
    notifyListeners();
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isHindi', _isHindi);
    await prefs.setDouble('openingBalance', _openingBalance);
    
    final tData = _transactions.map((t) => jsonEncode(t.toMap())).toList();
    await prefs.setStringList('transactions', tData);
    
    final dData = _debts.map((d) => jsonEncode(d.toMap())).toList();
    await prefs.setStringList('debts', dData);
  }

  List<Transaction> get transactions => [..._transactions];
  List<Debt> get debts => [..._debts];

  double get totalIncome => _transactions
      .where((t) => t.type == TransactionType.income)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpenses => _transactions
      .where((t) => t.type == TransactionType.expense)
      .fold(0, (sum, t) => sum + t.amount);

  double get netBalance => _openingBalance + totalIncome - totalExpenses;

  double get totalLent => _debts
      .where((d) => d.type == DebtType.lent && !d.isPaid)
      .fold(0, (sum, d) => sum + d.amount);

  double get totalOwed => _debts
      .where((d) => d.type == DebtType.owed && !d.isPaid)
      .fold(0, (sum, d) => sum + d.amount);

  void toggleLanguage() {
    _isHindi = !_isHindi;
    _saveData();
    notifyListeners();
  }

  void addTransaction(Transaction transaction) {
    _transactions.insert(0, transaction); // Add to top
    _saveData();
    notifyListeners();
  }

  void updateTransaction(Transaction updatedTransaction) {
    final index = _transactions.indexWhere((t) => t.id == updatedTransaction.id);
    if (index != -1) {
      _transactions[index] = updatedTransaction;
      _saveData();
      notifyListeners();
    }
  }

  void addDebt(Debt debt) {
    _debts.insert(0, debt); // Add to top
    _saveData();
    notifyListeners();
  }

  void updateDebt(Debt updatedDebt) {
    final index = _debts.indexWhere((d) => d.id == updatedDebt.id);
    if (index != -1) {
      _debts[index] = updatedDebt;
      _saveData();
      notifyListeners();
    }
  }

  void deleteTransaction(String id) {
    _transactions.removeWhere((t) => t.id == id);
    _saveData();
    notifyListeners();
  }

  void deleteDebt(String id) {
    _debts.removeWhere((d) => d.id == id);
    _saveData();
    notifyListeners();
  }

  void markDebtAsPaid(String id) {
    final index = _debts.indexWhere((d) => d.id == id);
    if (index != -1) {
      final updatedDebt = Debt(
        id: _debts[index].id,
        personName: _debts[index].personName,
        amount: _debts[index].amount,
        dueDate: _debts[index].dueDate,
        type: _debts[index].type,
        descriptionEn: _debts[index].descriptionEn,
        descriptionHi: _debts[index].descriptionHi,
        isPaid: true,
      );
      _debts[index] = updatedDebt;
      _saveData();
      notifyListeners();
    }
  }

  void processVoiceCommand(Map<String, dynamic> data) {
    if (data['type'] == 'transaction') {
      final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
      _transactions.add(Transaction(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        titleEn: data['title'] ?? 'Voice Entry',
        titleHi: data['title'] ?? 'वॉयस एंट्री',
        amount: amount,
        date: DateTime.now(),
        type: data['subType'] == 'income' ? TransactionType.income : TransactionType.expense,
        categoryEn: 'Voice',
        categoryHi: 'वॉयस',
      ));
    } else if (data['type'] == 'debt') {
      final personName = data['person'] ?? 'Unknown';
      final amount = (data['amount'] as num?)?.toDouble() ?? 0.0;
      final subType = data['subType'];
      
      int index = _debts.indexWhere((d) => 
        d.personName.toLowerCase() == personName.toLowerCase() && !d.isPaid
      );

      if (index != -1 && (subType == 'repaid' || subType == 'returned')) {
        final currentAmount = _debts[index].amount;
        final newAmount = currentAmount - amount;
        
        if (newAmount <= 0) {
          _debts[index] = Debt(
            id: _debts[index].id,
            personName: _debts[index].personName,
            amount: 0,
            dueDate: _debts[index].dueDate,
            type: _debts[index].type,
            descriptionEn: _debts[index].descriptionEn,
            descriptionHi: _debts[index].descriptionHi,
            isPaid: true,
          );
        } else {
          _debts[index] = Debt(
            id: _debts[index].id,
            personName: _debts[index].personName,
            amount: newAmount,
            dueDate: _debts[index].dueDate,
            type: _debts[index].type,
            descriptionEn: _debts[index].descriptionEn,
            descriptionHi: _debts[index].descriptionHi,
            isPaid: false,
          );
        }
      } else {
        _debts.add(Debt(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          personName: personName,
          amount: amount,
          dueDate: DateTime.now().add(const Duration(days: 30)),
          type: subType == 'lent' ? DebtType.lent : DebtType.owed,
          descriptionEn: 'Voice Entry',
          descriptionHi: 'वॉयस एंट्री',
        ));
      }
    }
    _saveData();
    notifyListeners();
  }
}

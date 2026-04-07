import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../models/transaction.dart';
import '../widgets/clay_container.dart';

class TransactionScreen extends StatelessWidget {
  static const List<Map<String, String>> _expenseCategories = [
    {'en': 'General', 'hi': 'सामान्य'},
    {'en': 'Seeds', 'hi': 'बीज'},
    {'en': 'Fertilizer', 'hi': 'खाद'},
    {'en': 'Labor', 'hi': 'मज़दूरी'},
    {'en': 'Diesel', 'hi': 'डीज़ल'},
    {'en': 'Maintenance', 'hi': 'मरम्मत'},
  ];

  static const List<Map<String, String>> _incomeCategories = [
    {'en': 'General', 'hi': 'सामान्य'},
    {'en': 'Crop Sale', 'hi': 'फसल की बिक्री'},
    {'en': 'Milk Sale', 'hi': 'दूध की बिक्री'},
    {'en': 'Other', 'hi': 'अन्य'},
  ];

  const TransactionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isHi = appState.isHindi;

    return Container(
      color: const Color(0xFFF5F5F5),
      child: appState.transactions.isEmpty
          ? Center(
              child: Text(
                isHi ? 'कोई लेनदेन नहीं मिला' : 'No transactions found',
                style: const TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appState.transactions.length,
              itemBuilder: (context, index) {
                final t = appState.transactions[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: ClayContainer(
                    baseColor: Colors.white,
                    borderRadius: 20,
                    depth: 5,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: t.type == TransactionType.income
                            ? Colors.green.shade100
                            : Colors.red.shade100,
                        child: Icon(
                          t.type == TransactionType.income
                              ? Icons.add
                              : Icons.remove,
                          color: t.type == TransactionType.income
                              ? Colors.green
                              : Colors.red,
                        ),
                      ),
                      title: Text(
                        isHi ? t.titleHi : t.titleEn,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(isHi ? t.categoryHi : t.categoryEn),
                          Text(
                            DateFormat('dd MMM yyyy, hh:mm a').format(t.date),
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0).format(t.amount),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                              color: t.type == TransactionType.income
                                  ? Colors.green.shade700
                                  : Colors.red.shade700,
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blueGrey),
                            onPressed: () => _showEditDialog(context, appState, t),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.grey),
                            onPressed: () => _confirmDelete(context, appState, t.id),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  static void showAddDialog(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);
    final isHi = appState.isHindi;
    final titleController = TextEditingController();
    final amountController = TextEditingController();
    TransactionType selectedType = TransactionType.expense;
    Map<String, String> selectedCategory = _expenseCategories.first;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isHi ? 'नया लेनदेन' : 'New Transaction'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: isHi ? 'विवरण' : 'Title',
                  ),
                ),
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: isHi ? 'राशि (₹)' : 'Amount (₹)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ChoiceChip(
                      label: Text(isHi ? 'खर्चा' : 'Expense'),
                      selected: selectedType == TransactionType.expense,
                      onSelected: (val) {
                        if (val) {
                          setState(() {
                            selectedType = TransactionType.expense;
                            selectedCategory = _expenseCategories.first;
                          });
                        }
                      },
                    ),
                    ChoiceChip(
                      label: Text(isHi ? 'कमाई' : 'Income'),
                      selected: selectedType == TransactionType.income,
                      onSelected: (val) {
                        if (val) {
                          setState(() {
                            selectedType = TransactionType.income;
                            selectedCategory = _incomeCategories.first;
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Map<String, String>>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: isHi ? 'श्रेणी' : 'Category',
                  ),
                  items: (selectedType == TransactionType.expense ? _expenseCategories : _incomeCategories)
                      .map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(isHi ? cat['hi']! : cat['en']!),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => selectedCategory = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isHi ? 'रद्द करें' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty &&
                    amountController.text.isNotEmpty) {
                  appState.addTransaction(Transaction(
                    id: DateTime.now().toString(),
                    titleEn: titleController.text,
                    titleHi: titleController.text,
                    amount: double.tryParse(amountController.text) ?? 0,
                    date: DateTime.now(),
                    type: selectedType,
                    categoryEn: selectedCategory['en']!,
                    categoryHi: selectedCategory['hi']!,
                  ));
                  Navigator.pop(context);
                }
              },
              child: Text(isHi ? 'जोड़ें' : 'Add'),
            ),
          ],
        ),
      ),
    );
  }

  static void _showEditDialog(BuildContext context, AppState appState, Transaction t) {
    final isHi = appState.isHindi;
    final titleController = TextEditingController(text: isHi ? t.titleHi : t.titleEn);
    final amountController = TextEditingController(text: t.amount.toString());
    TransactionType selectedType = t.type;
    
    // Find initial category matching target or default to General
    final cats = selectedType == TransactionType.expense ? _expenseCategories : _incomeCategories;
    Map<String, String> selectedCategory = cats.firstWhere(
      (c) => c['en'] == t.categoryEn, 
      orElse: () => cats.first
    );

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isHi ? 'विवरण बदलें' : 'Edit Transaction'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    labelText: isHi ? 'विवरण' : 'Title',
                  ),
                ),
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: isHi ? 'राशि (₹)' : 'Amount (₹)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ChoiceChip(
                      label: Text(isHi ? 'खर्चा' : 'Expense'),
                      selected: selectedType == TransactionType.expense,
                      onSelected: (val) {
                        if (val) {
                          setState(() {
                            selectedType = TransactionType.expense;
                            selectedCategory = _expenseCategories.first;
                          });
                        }
                      },
                    ),
                    ChoiceChip(
                      label: Text(isHi ? 'कमाई' : 'Income'),
                      selected: selectedType == TransactionType.income,
                      onSelected: (val) {
                        if (val) {
                          setState(() {
                            selectedType = TransactionType.income;
                            selectedCategory = _incomeCategories.first;
                          });
                        }
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Map<String, String>>(
                  value: selectedCategory,
                  decoration: InputDecoration(
                    labelText: isHi ? 'श्रेणी' : 'Category',
                  ),
                  items: (selectedType == TransactionType.expense ? _expenseCategories : _incomeCategories)
                      .map((cat) => DropdownMenuItem(
                            value: cat,
                            child: Text(isHi ? cat['hi']! : cat['en']!),
                          ))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => selectedCategory = val);
                    }
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(isHi ? 'रद्द करें' : 'Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleController.text.isNotEmpty &&
                    amountController.text.isNotEmpty) {
                  appState.updateTransaction(Transaction(
                    id: t.id,
                    titleEn: isHi ? t.titleEn : titleController.text,
                    titleHi: isHi ? titleController.text : t.titleHi,
                    amount: double.tryParse(amountController.text) ?? t.amount,
                    date: t.date,
                    type: selectedType,
                    categoryEn: selectedCategory['en']!,
                    categoryHi: selectedCategory['hi']!,
                  ));
                  Navigator.pop(context);
                }
              },
              child: Text(isHi ? 'सेव करें' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }

  static void _confirmDelete(BuildContext context, AppState appState, String id) {
    final isHi = appState.isHindi;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isHi ? 'विवरण हटाएं?' : 'Delete Transaction?'),
        content: Text(isHi ? 'क्या आप इस लेनदेन को हटाना चाहते हैं?' : 'Are you sure you want to delete this transaction?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isHi ? 'नहीं' : 'No'),
          ),
          TextButton(
            onPressed: () {
              appState.deleteTransaction(id);
              Navigator.pop(context);
            },
            child: Text(isHi ? 'हाँ' : 'Yes', style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/app_state.dart';
import '../models/debt.dart';
import '../widgets/clay_container.dart';

class DebtScreen extends StatelessWidget {
  const DebtScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isHi = appState.isHindi;

    return Container(
      color: const Color(0xFFF5F5F5),
      child: appState.debts.isEmpty
          ? Center(
              child: Text(
                isHi ? 'कोई उधार नहीं मिला' : 'No debts found',
                style: const TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: appState.debts.length,
              itemBuilder: (context, index) {
                final d = appState.debts[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16.0),
                  child: ClayContainer(
                    baseColor: Colors.white,
                    borderRadius: 20,
                    depth: 5,
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: d.type == DebtType.lent
                            ? Colors.orange.shade100
                            : Colors.deepPurple.shade100,
                        child: Icon(
                          d.type == DebtType.lent
                              ? Icons.arrow_outward
                              : Icons.arrow_downward,
                          color: d.type == DebtType.lent
                              ? Colors.orange.shade800
                              : Colors.deepPurple,
                        ),
                      ),
                      title: Text(
                        d.personName,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(isHi ? d.descriptionHi : d.descriptionEn),
                          Text(
                            DateFormat('dd MMM yyyy, hh:mm a').format(d.dueDate),
                            style: const TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0).format(d.amount),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              if (d.isPaid)
                                Text(
                                  isHi ? 'चुकाया गया' : 'Paid',
                                  style: const TextStyle(color: Colors.green, fontSize: 12),
                                ),
                            ],
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blueGrey),
                            onPressed: () => _showEditDialog(context, appState, d),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, color: Colors.grey),
                            onPressed: () => _confirmDelete(context, appState, d.id),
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
    final nameController = TextEditingController();
    final amountController = TextEditingController();
    final descEnController = TextEditingController();
    final descHiController = TextEditingController();
    DebtType selectedType = DebtType.owed;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isHi ? 'नया उधार' : 'New Debt'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: isHi ? 'नाम' : 'Person Name',
                  ),
                ),
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: isHi ? 'राशि (₹)' : 'Amount (₹)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: descEnController,
                  decoration: const InputDecoration(labelText: 'Description (En)'),
                ),
                TextField(
                  controller: descHiController,
                  decoration: const InputDecoration(labelText: 'विवरण (हिंदी)'),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ChoiceChip(
                      label: Text(isHi ? 'देना है' : 'You Owe'),
                      selected: selectedType == DebtType.owed,
                      onSelected: (val) =>
                          setState(() => selectedType = DebtType.owed),
                    ),
                    ChoiceChip(
                      label: Text(isHi ? 'लेना है' : 'You Lent'),
                      selected: selectedType == DebtType.lent,
                      onSelected: (val) =>
                          setState(() => selectedType = DebtType.lent),
                    ),
                  ],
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
                if (nameController.text.isNotEmpty &&
                    amountController.text.isNotEmpty) {
                  appState.addDebt(Debt(
                    id: DateTime.now().toString(),
                    personName: nameController.text,
                    amount: double.tryParse(amountController.text) ?? 0,
                    dueDate: DateTime.now().add(const Duration(days: 30)),
                    type: selectedType,
                    descriptionEn: descEnController.text,
                    descriptionHi: descHiController.text,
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

  static void _showEditDialog(BuildContext context, AppState appState, Debt d) {
    final isHi = appState.isHindi;
    final nameController = TextEditingController(text: d.personName);
    final amountController = TextEditingController(text: d.amount.toString());
    final descEnController = TextEditingController(text: d.descriptionEn);
    final descHiController = TextEditingController(text: d.descriptionHi);
    DebtType selectedType = d.type;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(isHi ? 'विवरण बदलें' : 'Edit Debt'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(
                    labelText: isHi ? 'नाम' : 'Person Name',
                  ),
                ),
                TextField(
                  controller: amountController,
                  decoration: InputDecoration(
                    labelText: isHi ? 'राशि (₹)' : 'Amount (₹)',
                  ),
                  keyboardType: TextInputType.number,
                ),
                TextField(
                  controller: descEnController,
                  decoration: const InputDecoration(labelText: 'Description (En)'),
                ),
                TextField(
                  controller: descHiController,
                  decoration: const InputDecoration(labelText: 'विवरण (हिंदी)'),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    ChoiceChip(
                      label: Text(isHi ? 'देना है' : 'You Owe'),
                      selected: selectedType == DebtType.owed,
                      onSelected: (val) =>
                          setState(() => selectedType = DebtType.owed),
                    ),
                    ChoiceChip(
                      label: Text(isHi ? 'लेना है' : 'You Lent'),
                      selected: selectedType == DebtType.lent,
                      onSelected: (val) =>
                          setState(() => selectedType = DebtType.lent),
                    ),
                  ],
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
                if (nameController.text.isNotEmpty &&
                    amountController.text.isNotEmpty) {
                  appState.updateDebt(Debt(
                    id: d.id,
                    personName: nameController.text,
                    amount: double.tryParse(amountController.text) ?? d.amount,
                    dueDate: d.dueDate,
                    type: selectedType,
                    descriptionEn: descEnController.text,
                    descriptionHi: descHiController.text,
                    isPaid: d.isPaid,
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
        title: Text(isHi ? 'विवरण हटाएं?' : 'Delete Debt?'),
        content: Text(isHi ? 'क्या आप इस उधार को हटाना चाहते हैं?' : 'Are you sure you want to delete this debt record?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isHi ? 'नहीं' : 'No'),
          ),
          TextButton(
            onPressed: () {
              appState.deleteDebt(id);
              Navigator.pop(context);
            },
            child: Text(isHi ? 'हाँ' : 'Yes', style: const TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

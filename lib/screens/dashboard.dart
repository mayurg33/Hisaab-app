import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/app_state.dart';
import '../widgets/clay_container.dart';
import '../models/transaction.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final isHi = appState.isHindi;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 30.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _ClaySummaryCard(
            title: isHi ? 'कुल शेष' : 'Total Balance',
            amount: appState.netBalance,
            color: Colors.blue.shade100,
            textColor: Colors.blue.shade900,
            isInteractive: true,
            onTap: () => _showInitialBalanceDialog(context, appState),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: _ClaySmallCard(
                  title: isHi ? 'कमाई' : 'Income',
                  amount: appState.totalIncome,
                  color: Colors.green.shade100,
                  iconColor: Colors.green.shade800,
                  icon: Icons.trending_up,
                ),
              ),
              const SizedBox(width: 20),
              Expanded(
                child: _ClaySmallCard(
                  title: isHi ? 'खर्चे' : 'Expenses',
                  amount: appState.totalExpenses,
                  color: Colors.red.shade100,
                  iconColor: Colors.red.shade800,
                  icon: Icons.trending_down,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _ClaySummaryCard(
            title: isHi ? 'कुल उधार (लेना)' : 'Total Owed to You',
            amount: appState.totalLent,
            color: Colors.orange.shade100,
            textColor: Colors.orange.shade900,
          ),
          const SizedBox(height: 24),
          _ClaySummaryCard(
            title: isHi ? 'कुल उधार (देना)' : 'Total You Owe',
            amount: appState.totalOwed,
            color: Colors.deepPurple.shade100,
            textColor: Colors.deepPurple.shade900,
          ),
          const SizedBox(height: 24),
          if (appState.totalExpenses > 0) _buildExpenseChart(context, appState),
          const SizedBox(height: 50), // padding at bottom
        ],
      ),
    );
  }

  void _showInitialBalanceDialog(BuildContext context, AppState appState) {
    final isHi = appState.isHindi;
    final controller = TextEditingController(text: appState.openingBalance.toString());
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isHi ? 'शुरुआती शेष राशी सेट करें' : 'Set Initial Balance'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: isHi ? 'राशि (₹)' : 'Amount (₹)',
            prefixIcon: const Icon(Icons.currency_rupee),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isHi ? 'रद्द करें' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final amount = double.tryParse(controller.text);
              if (amount != null) {
                appState.setOpeningBalance(amount);
              }
              Navigator.pop(context);
            },
            child: Text(isHi ? 'सेव करें' : 'Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseChart(BuildContext context, AppState appState) {
    final isHi = appState.isHindi;
    
    // Group expenses by category
    Map<String, double> categorySums = {};
    for (var t in appState.transactions.where((t) => t.type == TransactionType.expense)) {
      String cat = isHi ? t.categoryHi : t.categoryEn;
      categorySums[cat] = (categorySums[cat] ?? 0) + t.amount;
    }

    final colors = [
      Colors.red.shade400,
      Colors.blue.shade400,
      Colors.orange.shade400,
      Colors.purple.shade400,
      Colors.teal.shade400,
    ];

    List<PieChartSectionData> sections = [];
    int colorIndex = 0;
    categorySums.forEach((key, value) {
      if (value > 0) {
        sections.add(PieChartSectionData(
          color: colors[colorIndex % colors.length],
          value: value,
          title: '${(value / appState.totalExpenses * 100).toStringAsFixed(0)}%',
          radius: 60,
          titleStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
        ));
        colorIndex++;
      }
    });

    return ClayContainer(
      baseColor: Colors.white,
      borderRadius: 20,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Text(
              isHi ? 'खर्चों का विवरण' : 'Expense Breakdown',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.blueGrey),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 200,
              child: PieChart(
                PieChartData(
                  sections: sections,
                  sectionsSpace: 2,
                  centerSpaceRadius: 40,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: List.generate(categorySums.keys.length, (i) {
                final key = categorySums.keys.elementAt(i);
                return Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(width: 12, height: 12, color: colors[i % colors.length]),
                    const SizedBox(width: 4),
                    Text(key, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                  ],
                );
              }),
            ),
          ],
        ),
      ),
    );
  }
}

class _ClaySummaryCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;
  final Color textColor;
  final bool isInteractive;
  final VoidCallback? onTap;

  const _ClaySummaryCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.textColor,
    this.isInteractive = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ClayContainer(
        baseColor: color,
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Stack(
          children: [
            if (isInteractive)
              Positioned(
                right: 0,
                top: 0,
                child: Icon(Icons.edit, color: textColor.withOpacity(0.5), size: 18),
              ),
            Column(
              children: [
                Text(
                  title,
                  style: TextStyle(color: textColor.withOpacity(0.7), fontSize: 18, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Text(
                  NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 2).format(amount),
                  style: TextStyle(
                    color: textColor,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      ),
    );
  }
}

class _ClaySmallCard extends StatelessWidget {
  final String title;
  final double amount;
  final Color color;
  final Color iconColor;
  final IconData icon;

  const _ClaySmallCard({
    required this.title,
    required this.amount,
    required this.color,
    required this.iconColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return ClayContainer(
      baseColor: color,
      borderRadius: 25,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: iconColor, size: 28),
            const SizedBox(height: 8),
            Text(title, style: TextStyle(color: iconColor.withOpacity(0.8), fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(
              NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0).format(amount),
              style: TextStyle(
                color: iconColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

enum TransactionType { income, expense }

class Transaction {
  final String id;
  final String titleEn;
  final String titleHi;
  final double amount;
  final DateTime date;
  final TransactionType type;
  final String categoryEn;
  final String categoryHi;

  Transaction({
    required this.id,
    required this.titleEn,
    required this.titleHi,
    required this.amount,
    required this.date,
    required this.type,
    required this.categoryEn,
    required this.categoryHi,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titleEn': titleEn,
      'titleHi': titleHi,
      'amount': amount,
      'date': date.toIso8601String(),
      'type': type.index,
      'categoryEn': categoryEn,
      'categoryHi': categoryHi,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      titleEn: map['titleEn'],
      titleHi: map['titleHi'],
      amount: map['amount'],
      date: DateTime.parse(map['date']),
      type: TransactionType.values[map['type']],
      categoryEn: map['categoryEn'],
      categoryHi: map['categoryHi'],
    );
  }
}

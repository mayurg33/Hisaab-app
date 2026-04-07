enum DebtType { lent, owed }

class Debt {
  final String id;
  final String personName;
  final double amount;
  final DateTime dueDate;
  final DebtType type;
  final String descriptionEn;
  final String descriptionHi;
  final bool isPaid;

  Debt({
    required this.id,
    required this.personName,
    required this.amount,
    required this.dueDate,
    required this.type,
    required this.descriptionEn,
    required this.descriptionHi,
    this.isPaid = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'personName': personName,
      'amount': amount,
      'dueDate': dueDate.toIso8601String(),
      'type': type.index,
      'descriptionEn': descriptionEn,
      'descriptionHi': descriptionHi,
      'isPaid': isPaid,
    };
  }

  factory Debt.fromMap(Map<String, dynamic> map) {
    return Debt(
      id: map['id'],
      personName: map['personName'],
      amount: map['amount'],
      dueDate: DateTime.parse(map['dueDate']),
      type: DebtType.values[map['type']],
      descriptionEn: map['descriptionEn'],
      descriptionHi: map['descriptionHi'],
      isPaid: map['isPaid'],
    );
  }
}

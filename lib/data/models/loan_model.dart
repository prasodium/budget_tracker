// lib/data/models/loan_model.dart

class LoanModel {
  final int? id;
  final String personName;
  final String type; // 'borrowed' or 'lent'
  final double amount;
  final double remainingAmount;
  final DateTime date;
  final String? note;

  LoanModel({
    this.id,
    required this.personName,
    required this.type,
    required this.amount,
    required this.remainingAmount,
    required this.date,
    this.note,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'person_name': personName,
      'type': type,
      'amount': amount,
      'remaining_amount': remainingAmount,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  factory LoanModel.fromMap(Map<String, dynamic> map) {
    return LoanModel(
      id: map['id'],
      personName: map['person_name'],
      type: map['type'],
      amount: map['amount'],
      remainingAmount: map['remaining_amount'],
      date: DateTime.parse(map['date']),
      note: map['note'],
    );
  }
}

import 'transaction_type.dart';

class Transaction {
  final String id;
  final double amount;
  final String category;
  final String categoryId;
  final DateTime date;
  final String? note;
  final TransactionType type;

  Transaction({
    required this.id,
    required this.amount,
    required this.category,
    required this.categoryId,
    required this.date,
    this.note,
    required this.type,
  });

  // Factory constructor for creating new transactions
  factory Transaction.create({
    required double amount,
    required String category,
    DateTime? date,
    String? note,
  }) {
    return Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      amount: amount,
      category: category,
      categoryId: category,
      date: date ?? DateTime.now(),
      note: note,
      type: TransactionType.expense,
    );
  }

  Transaction copyWith({
    String? id,
    double? amount,
    String? category,
    String? categoryId,
    DateTime? date,
    String? note,
    TransactionType? type,
  }) {
    return Transaction(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      category: category ?? this.category,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      note: note ?? this.note,
      type: type ?? this.type,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'categoryId': categoryId,
      'date': date.toIso8601String(),
      'note': note,
      'type': type.name,
    };
  }

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      amount: json['amount'].toDouble(),
      category: json['category'],
      categoryId: json['categoryId'],
      date: DateTime.parse(json['date']),
      note: json['note'],
      type: TransactionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => TransactionType.expense,
      ),
    );
  }

  @override
  String toString() {
    return 'Transaction(id: $id, amount: $amount, category: $category, date: $date, note: $note)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is Transaction &&
      other.id == id &&
      other.amount == amount &&
      other.category == category &&
      other.date == date &&
      other.note == note;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      amount.hashCode ^
      category.hashCode ^
      date.hashCode ^
      note.hashCode;
  }
}
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_proj/models/transaction.dart';
import 'package:flutter_proj/models/transaction_type.dart';

void main() {
  group('Transaction Model Tests', () {
    test('Transaction creates transaction correctly', () {
      final transaction = Transaction(
        id: '1',
        amount: 100.0,
        category: 'Test Category',
        categoryId: '1',
        date: DateTime(2023, 1, 1),
        type: TransactionType.income,
      );

      expect(transaction.id, '1');
      expect(transaction.amount, 100.0);
      expect(transaction.category, 'Test Category');
      expect(transaction.categoryId, '1');
      expect(transaction.date, DateTime(2023, 1, 1));
      expect(transaction.type, TransactionType.income);
    });

    test('fromJson creates transaction from JSON', () {
      final json = {
        'id': '1',
        'amount': 100.0,
        'category': 'Test Category',
        'categoryId': '1',
        'date': '2023-01-01T00:00:00.000',
        'type': 'income',
      };

      final transaction = Transaction.fromJson(json);

      expect(transaction.id, '1');
      expect(transaction.amount, 100.0);
      expect(transaction.category, 'Test Category');
      expect(transaction.categoryId, '1');
      expect(transaction.date, DateTime(2023, 1, 1));
      expect(transaction.type, TransactionType.income);
    });

    test('toJson creates JSON from transaction', () {
      final transaction = Transaction(
        id: '1',
        amount: 100.0,
        category: 'Test Category',
        categoryId: '1',
        date: DateTime(2023, 1, 1),
        type: TransactionType.income,
      );

      final json = transaction.toJson();

      expect(json['id'], '1');
      expect(json['amount'], 100.0);
      expect(json['category'], 'Test Category');
      expect(json['categoryId'], '1');
      expect(json['date'], '2023-01-01T00:00:00.000');
      expect(json['type'], 'income');
    });
  });
}
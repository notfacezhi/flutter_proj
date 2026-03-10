import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_proj/models/transaction.dart';
import 'package:flutter_proj/models/transaction_type.dart';
import 'package:flutter_proj/services/transaction_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Transaction Service Tests', () {
    late TransactionService transactionService;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      transactionService = TransactionService();
    });

    test('save and get transactions', () async {
      final transaction = Transaction(
        id: '1',
        amount: 100.0,
        category: 'Test Category',
        categoryId: '1',
        date: DateTime(2023, 1, 1),
        type: TransactionType.income,
      );

      await transactionService.saveTransaction(transaction);
      final transactions = await transactionService.getTransactions();

      expect(transactions.length, 1);
      expect(transactions.first.id, '1');
      expect(transactions.first.amount, 100.0);
      expect(transactions.first.category, 'Test Category');
      expect(transactions.first.date, DateTime(2023, 1, 1));
      expect(transactions.first.type, TransactionType.income);
    });

    test('get monthly totals', () async {
      final now = DateTime.now();
      final firstOfMonth = DateTime(now.year, now.month, 1);

      final transaction1 = Transaction(
        id: '1',
        amount: 100.0,
        category: 'Test Category',
        categoryId: '1',
        date: firstOfMonth,
        type: TransactionType.income,
      );

      final transaction2 = Transaction(
        id: '2',
        amount: -50.0,
        category: 'Test Category',
        categoryId: '1',
        date: firstOfMonth,
        type: TransactionType.expense,
      );

      await transactionService.saveTransaction(transaction1);
      await transactionService.saveTransaction(transaction2);

      final monthlyTotals = await transactionService.getMonthlyTotals();

      expect(monthlyTotals['income'], 100.0);
      expect(monthlyTotals['expense'], 50.0);
    });
  });
}
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction_model.dart';

class TransactionService {
  static const String _transactionsKey = 'transactions';
  static const String _categoriesKey = 'categories';

  Future<List<Transaction>> getTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = prefs.getString(_transactionsKey);

    if (transactionsJson == null) {
      return [];
    }

    final List<dynamic> decoded = jsonDecode(transactionsJson);
    return decoded.map((json) => Transaction.fromJson(json)).toList();
  }

  Future<bool> saveTransaction(Transaction transaction) async {
    final transactions = await getTransactions();
    final existingIndex = transactions.indexWhere(
      (t) => t.id == transaction.id,
    );

    if (existingIndex >= 0) {
      transactions[existingIndex] = transaction;
    } else {
      transactions.add(transaction);
    }

    return await saveTransactions(transactions);
  }

  Future<bool> saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final transactionsJson = jsonEncode(transactions);
    return await prefs.setString(_transactionsKey, transactionsJson);
  }

  Future<bool> deleteTransaction(String id) async {
    final transactions = await getTransactions();
    transactions.removeWhere((t) => t.id == id);
    return await saveTransactions(transactions);
  }

  Map<String, double> getCategoryTotals() {
    final transactions = await getTransactions();

    Map<String, double> totals = {};

    for (final transaction in transactions) {
      final amount = transaction.amount.abs();
      if (transaction.type == TransactionType.expense) {
        totals[transaction.category] = (totals[transaction.category] ?? 0) + amount;
      } else {
        totals[transaction.category] = (totals[transaction.category] ?? 0) - amount;
      }
    }

    return totals;
  }

  Map<String, double> getMonthlyTotals() {
    final transactions = await getTransactions();
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);

    Map<String, double> totals = {};

    for (final transaction in transactions) {
      if (isSameDay(transaction.date, currentMonth)) {
        final amount = transaction.amount;
        if (amount > 0) {
          totals['income'] = (totals['income'] ?? 0) + amount;
        } else {
          totals['expense'] = (totals['expense'] ?? 0).abs() + amount.abs();
        }
      }
    }

    return totals;
  }

  List<Transaction> filterTransactionsByCategory(String category) {
    final transactions = await getTransactions();
    return transactions
        .where((t) => t.category == category)
        .toList();
  }

  List<Transaction> filterTransactionsByDateRange(DateTime startDate, DateTime endDate) {
    final transactions = await getTransactions();
    return transactions
        .where((t) => t.date.isAfter(startDate.subtract(Duration(days: 1))) &&
                    t.date.isBefore(endDate.add(Duration(days: 1))))
        .toList();
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
           a.month == b.month &&
           a.day == b.day;
  }
}
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/transaction_type.dart';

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

  Future<List<Category>> getCategories() async {
    final prefs = await SharedPreferences.getInstance();
    final categoriesJson = prefs.getString(_categoriesKey);

    if (categoriesJson == null) {
      await saveCategories(Category.defaultCategories);
      return Category.defaultCategories;
    }

    final List<dynamic> decoded = jsonDecode(categoriesJson);
    return decoded.map((json) => Category.fromJson(json)).toList();
  }

  Future<bool> saveCategories(List<Category> categories) async {
    final prefs = await SharedPreferences.getInstance();
    final categoriesJson = jsonEncode(categories);
    return await prefs.setString(_categoriesKey, categoriesJson);
  }

  Future<Map<String, double>> getCategoryTotals() async {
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

  Future<Map<String, double>> getMonthlyTotals() async {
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

  Future<List<Transaction>> filterTransactionsByCategory(String category) async {
    final transactions = await getTransactions();
    return transactions
        .where((t) => t.category == category)
        .toList();
  }

  Future<List<Transaction>> filterTransactionsByDateRange(DateTime startDate, DateTime endDate) async {
    final transactions = await getTransactions();
    return transactions
        .where((t) => t.date.isAfter(startDate.subtract(Duration(days: 1))) &&
                    t.date.isBefore(endDate.add(Duration(days: 1))))
        .toList();
  }

  Future<List<Transaction>> getTransactionsByDate(DateTime date) async {
    final transactions = await getTransactions();
    return transactions
        .where((t) => isSameDay(t.date, date))
        .toList();
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
           a.month == b.month &&
           a.day == b.day;
  }
}
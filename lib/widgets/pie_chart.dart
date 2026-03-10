import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/transaction.dart';
import '../models/category.dart';
import '../models/transaction_type.dart';

class PieChartWidget extends StatelessWidget {
  final List<Transaction> transactions;
  final List<Category> categories;

  const PieChartWidget({
    super.key,
    required this.transactions,
    required this.categories,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 300,
      child: transactions.isEmpty
          ? const Center(
              child: Text(
                '暂无数据',
                style: TextStyle(fontSize: 16),
              ),
            )
          : PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 40,
                sections: _getSections(),
              ),
            ),
    );
  }

  List<PieChartSectionData> _getSections() {
    final Map<String, double> categoryTotals = {};
    final totalAmount = transactions
        .where((t) => t.type == TransactionType.expense)
        .fold(0.0, (sum, t) => sum + t.amount.abs());

    for (final category in categories) {
      categoryTotals[category.name] = transactions
          .where((t) => t.category == category.name && t.type == TransactionType.expense)
          .fold(0.0, (sum, t) => sum + t.amount.abs());
    }

    return categories.map((category) {
      final amount = categoryTotals[category.name] ?? 0;
      final percentage = totalAmount == 0 ? 0 : (amount / totalAmount * 100);

      return PieChartSectionData(
        color: category.color,
        value: amount,
        title: '${percentage.toStringAsFixed(1)}%',
        titleStyle: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        radius: 60,
        titlePositionPercentageOffset: 0.6,
      );
    }).toList();
  }

  Color _getCategoryColor(String categoryName) {
    switch (categoryName) {
      case '餐饮':
        return Colors.red;
      case '购物':
        return Colors.blue;
      case '交通':
        return Colors.green;
      case '娱乐':
        return Colors.orange;
      case '医疗':
        return Colors.purple;
      case '教育':
        return Colors.teal;
      default:
        return Colors.grey;
    }
  }
}
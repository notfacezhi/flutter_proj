import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class PieChartComponent extends StatelessWidget {
  final double foodTotal;
  final double shoppingTotal;

  const PieChartComponent({
    super.key,
    required this.foodTotal,
    required this.shoppingTotal,
  });

  @override
  Widget build(BuildContext context) {
    final total = foodTotal + shoppingTotal;

    if (total == 0) {
      return const Center(
        child: Text(
          '暂无数据',
          style: TextStyle(fontSize: 16),
        ),
      );
    }

    final foodPercentage = foodTotal / total * 100;
    final shoppingPercentage = shoppingTotal / total * 100;

    return PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections: [
          PieChartSectionData(
            color: Colors.red,
            value: foodTotal,
            title: '${foodPercentage.toStringAsFixed(1)}%',
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            radius: 60,
          ),
          PieChartSectionData(
            color: Colors.blue,
            value: shoppingTotal,
            title: '${shoppingPercentage.toStringAsFixed(1)}%',
            titleStyle: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            radius: 60,
          ),
        ],
      ),
    );
  }
}
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/transaction_service.dart';
import '../models/transaction.dart';
import '../widgets/transaction_card.dart';
import '../widgets/pie_chart_component.dart';
import 'add_transaction_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TransactionService _transactionService;
  DateTime _selectedDate = DateTime.now();
  List<Transaction> _transactions = [];
  double _foodTotal = 0;
  double _shoppingTotal = 0;

  @override
  void initState() {
    super.initState();
    _transactionService = TransactionService();
    _loadData();
  }

  Future<void> _loadData() async {
    final transactions = await _transactionService.getTransactionsByDate(_selectedDate);
    setState(() {
      _transactions = transactions;
      _calculateTotals();
    });
  }

  void _calculateTotals() {
    _foodTotal = _transactions
        .where((t) => t.category == '餐饮')
        .fold(0, (sum, t) => sum + t.amount);

    _shoppingTotal = _transactions
        .where((t) => t.category == '购物')
        .fold(0, (sum, t) => sum + t.amount);
  }

  void _previousDay() {
    setState(() {
      _selectedDate = _selectedDate.subtract(const Duration(days: 1));
    });
    _loadData();
  }

  void _nextDay() {
    setState(() {
      _selectedDate = _selectedDate.add(const Duration(days: 1));
    });
    _loadData();
  }

  void _addTransaction() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTransactionScreen(),
      ),
    ).then((_) {
      _loadData();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('yyyy年MM月dd日 EEEE');
    final dateStr = dateFormat.format(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('每日记账'),
      ),
      body: Column(
        children: [
          // Date selector
          Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: _previousDay,
                ),
                Text(
                  dateStr,
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: _nextDay,
                ),
              ],
            ),
          ),

          // Statistics cards
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text('餐饮', style: TextStyle(fontSize: 16)),
                          Text('¥$_foodTotal', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text('购物', style: TextStyle(fontSize: 16)),
                          Text('¥$_shoppingTotal', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Pie chart
          Card(
            margin: const EdgeInsets.all(16),
            child: SizedBox(
              height: 200,
              child: PieChartComponent(
                foodTotal: _foodTotal,
                shoppingTotal: _shoppingTotal,
              ),
            ),
          ),

          // Transaction list
          Expanded(
            child: _transactions.isEmpty
                ? const Center(child: Text('暂无交易记录'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _transactions.length,
                    itemBuilder: (context, index) {
                      return TransactionCard(transaction: _transactions[index]);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTransaction,
        child: const Icon(Icons.add),
      ),
    );
  }
}
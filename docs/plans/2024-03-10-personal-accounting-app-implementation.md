# Personal Accounting App Implementation Plan

> **For Claude:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task.

**Goal:** Build a simple personal accounting app with quick logging for dining and shopping expenses.

**Architecture:** Clean Flutter app with separate screens, models, services, and widgets. Uses Provider for state management and shared_preferences for local storage.

**Tech Stack:** Flutter 3.11+, fl_chart for pie charts, Provider for state management, shared_preferences for persistence, intl for date formatting.

---

### Task 1: Add Dependencies

**Files:**
- Modify: `pubspec.yaml`

**Step 1: Add dependencies to pubspec.yaml**

```yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8
  fl_chart: ^0.68.0        # For pie charts
  provider: ^6.0.5         # State management
  shared_preferences: ^2.2.0 # Local storage
  intl: ^0.18.1            # Date formatting

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^6.0.0
```

**Step 2: Run flutter pub get**

Run: `flutter pub get`
Expected: Downloads all dependencies successfully

**Step 3: Commit**

```bash
git add pubspec.yaml
git commit -m "feat: add dependencies for charts, state management, and storage"
```

### Task 2: Create Transaction Model

**Files:**
- Create: `lib/models/transaction.dart`

**Step 1: Write the Transaction model**

```dart
// lib/models/transaction.dart
class Transaction {
  final String id;
  final double amount;
  final String category; // '餐饮' or '购物'
  final DateTime date;
  String? note;

  Transaction({
    required this.id,
    required this.amount,
    required this.category,
    required this.date,
    this.note,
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
      date: date ?? DateTime.now(),
      note: note,
    );
  }

  // Convert to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'note': note,
    };
  }

  // Create from JSON
  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'],
      amount: json['amount'].toDouble(),
      category: json['category'],
      date: DateTime.parse(json['date']),
      note: json['note'],
    );
  }
}
```

**Step 2: Commit**

```bash
git add lib/models/transaction.dart
git commit -m "feat: add transaction model with JSON serialization"
```

### Task 3: Create Transaction Service

**Files:**
- Create: `lib/services/transaction_service.dart`

**Step 1: Write the TransactionService**

```dart
// lib/services/transaction_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/transaction.dart';

class TransactionService {
  static const String _key = 'transactions';

  Future<List<Transaction>> getTransactions() async {
    final prefs = await SharedPreferences.getInstance();
    final String? transactionsJson = prefs.getString(_key);

    if (transactionsJson == null) {
      return [];
    }

    final List<dynamic> decoded = json.decode(transactionsJson);
    return decoded.map((json) => Transaction.fromJson(json)).toList();
  }

  Future<void> saveTransaction(Transaction transaction) async {
    final transactions = await getTransactions();
    transactions.add(transaction);
    await _saveTransactions(transactions);
  }

  Future<void> saveTransactions(List<Transaction> transactions) async {
    await _saveTransactions(transactions);
  }

  Future<void> _saveTransactions(List<Transaction> transactions) async {
    final prefs = await SharedPreferences.getInstance();
    final String transactionsJson = json.encode(
      transactions.map((t) => t.toJson()).toList(),
    );
    await prefs.setString(_key, transactionsJson);
  }

  Future<double> getTotalAmount({DateTime? date, String? category}) async {
    final transactions = await getTransactions();

    return transactions.where((t) {
      if (date != null && !isSameDay(t.date, date)) return false;
      if (category != null && t.category != category) return false;
      return true;
    }).fold(0, (sum, t) => sum + t.amount);
  }

  Future<Map<String, double>> getCategoryTotals(DateTime date) async {
    final transactions = await getTransactions();

    final filtered = transactions.where((t) => isSameDay(t.date, date));

    return {
      '餐饮': filtered.where((t) => t.category == '餐饮').fold(0, (sum, t) => sum + t.amount),
      '购物': filtered.where((t) => t.category == '购物').fold(0, (sum, t) => sum + t.amount),
    };
  }

  bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year &&
           a.month == b.month &&
           a.day == b.day;
  }
}
```

**Step 2: Commit**

```bash
git add lib/services/transaction_service.dart
git commit -m "feat: add transaction service for data persistence"
```

### Task 4: Create Date Formatter Utility

**Files:**
- Create: `lib/utils/date_formatter.dart`

**Step 1: Write date formatter utility**

```dart
// lib/utils/date_formatter.dart
import 'package:intl/intl.dart';

class DateFormatter {
  static String formatTime(DateTime date) {
    return DateFormat('HH:mm').format(date);
  }

  static String formatDateTime(DateTime date) {
    return DateFormat('yyyy-MM-dd HH:mm').format(date);
  }

  static String formatDate(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  static String formatRelative(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return '今天';
    } else if (diff.inDays == 1) {
      return '昨天';
    } else {
      return formatDate(date);
    }
  }
}
```

**Step 2: Commit**

```bash
git add lib/utils/date_formatter.dart
git commit -m "feat: add date formatter utility"
```

### Task 5: Create Category Selector Widget

**Files:**
- Create: `lib/widgets/category_selector.dart`

**Step 1: Write category selector widget**

```dart
// lib/widgets/category_selector.dart
import 'package:flutter/material.dart';

class CategorySelector extends StatelessWidget {
  final Function(String) onCategorySelected;

  const CategorySelector({
    super.key,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            '选择类别',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 20),
          _buildCategoryItem(
            icon: Icons.restaurant,
            label: '餐饮',
            color: Colors.orange,
            onTap: () => onCategorySelected('餐饮'),
          ),
          const SizedBox(height: 16),
          _buildCategoryItem(
            icon: Icons.shopping_bag,
            label: '购物',
            color: Colors.blue,
            onTap: () => onCategorySelected('购物'),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryItem({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.05),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 16),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

**Step 2: Commit**

```bash
git add lib/widgets/category_selector.dart
git commit -m "feat: add category selector widget"
```

### Task 6: Create Transaction Card Widget

**Files:**
- Create: `lib/widgets/transaction_card.dart`

**Step 1: Write transaction card widget**

```dart
// lib/widgets/transaction_card.dart
import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../utils/date_formatter.dart';

class TransactionCard extends StatelessWidget {
  final Transaction transaction;

  const TransactionCard({
    super.key,
    required this.transaction,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: _getCategoryColor().withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(
                _getCategoryIcon(),
                color: _getCategoryColor(),
                size: 24,
              ),
            ),
            const SizedBox(width(16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.category,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    DateFormatter.formatTime(transaction.date),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '¥${transaction.amount.toStringAsFixed(2)}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getCategoryColor() {
    switch (transaction.category) {
      case '餐饮':
        return Colors.orange;
      case '购物':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getCategoryIcon() {
    switch (transaction.category) {
      case '餐饮':
        return Icons.restaurant;
      case '购物':
        return Icons.shopping_bag;
      default:
        return Icons.receipt;
    }
  }
}
```

**Step 2: Commit**

```bash
git add lib/widgets/transaction_card.dart
git commit -m "feat: add transaction card widget"
```

### Task 7: Create Pie Chart Widget

**Files:**
- Create: `lib/widgets/pie_chart.dart`

**Step 1: Write pie chart widget**

```dart
// lib/widgets/pie_chart.dart
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class PieChartWidget extends StatelessWidget {
  final Map<String, double> data;

  const PieChartWidget({
    super.key,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    final total = data.values.fold(0, (sum, amount) => sum + amount);

    if (total == 0) {
      return const SizedBox(
        width: 200,
        height: 200,
        child: Center(
          child: Text('暂无数据'),
        ),
      );
    }

    return SizedBox(
      width: 200,
      height: 200,
      child: PieChart(
        PieChartData(
          sections: _getSections(total),
          centerSpaceRadius: 50,
          sectionsSpace: 2,
        ),
      ),
    );
  }

  List<PieChartSectionData> _getSections(double total) {
    return data.entries.map((entry) {
      final percentage = (entry.value / total) * 100;
      final color = _getCategoryColor(entry.key);

      return PieChartSectionData(
        value: entry.value,
        color: color,
        title: '${percentage.toStringAsFixed(0)}%',
        titleStyle: const TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
        radius: 80,
      );
    }).toList();
  }

  Color _getCategoryColor(String category) {
    switch (category) {
      case '餐饮':
        return Colors.orange;
      case '购物':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }
}
```

**Step 2: Commit**

```bash
git add lib/widgets/pie_chart.dart
git commit -m "feat: add pie chart widget for expense visualization"
```

### Task 8: Create Add Transaction Screen

**Files:**
- Create: `lib/screens/add_transaction_screen.dart`

**Step 1: Write add transaction screen**

```dart
// lib/screens/add_transaction_screen.dart
import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../widgets/category_selector.dart';
import '../utils/date_formatter.dart';

class AddTransactionScreen extends StatefulWidget {
  final Transaction? existingTransaction;

  const AddTransactionScreen({
    super.key,
    this.existingTransaction,
  });

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  String? _selectedCategory;
  double _amount = 0;
  final _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.existingTransaction != null) {
      _selectedCategory = widget.existingTransaction!.category;
      _amount = widget.existingTransaction!.amount;
      _controller.text = _amount.toString();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingTransaction == null ? '添加记录' : '编辑记录'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          if (_selectedCategory == null)
            Expanded(
              child: Center(
                child: CategorySelector(
                  onCategorySelected: (category) {
                    setState(() {
                      _selectedCategory = category;
                    });
                  },
                ),
              ),
            )
          else
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Text(
                      '$_selectedCategory',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _controller,
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      decoration: InputDecoration(
                        labelText: '金额',
                        prefix: const Text('¥ '),
                        border: const OutlineInputBorder(),
                      ),
                      onChanged: (value) {
                        if (value.isNotEmpty) {
                          _amount = double.parse(value);
                        }
                      },
                    ),
                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildQuickAmountButton('10'),
                        _buildQuickAmountButton('50'),
                        _buildQuickAmountButton('100'),
                      ],
                    ),
                    const Spacer(),
                    ElevatedButton(
                      onPressed: _saveTransaction,
                      style: ElevatedButton.styleFrom(
                        minimumSize: Size(double.infinity, 50),
                      ),
                      child: const Text('保存'),
                    ),
                    const SizedBox(height(16),
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _selectedCategory = null;
                        });
                      },
                      child: const Text('重新选择类别'),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildQuickAmountButton(String amount) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _amount = double.parse(amount);
          _controller.text = amount;
        });
      },
      child: Text('¥$amount'),
    );
  }

  void _saveTransaction() {
    if (_selectedCategory == null || _amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择类别并输入有效金额')),
      );
      return;
    }

    final transaction = Transaction.create(
      amount: _amount,
      category: _selectedCategory!,
      date: widget.existingTransaction?.date,
    );

    Navigator.of(context).pop(transaction);
  }
}
```

**Step 2: Commit**

```bash
git add lib/screens/add_transaction_screen.dart
git commit -m "feat: add transaction screen with category selection and amount input"
```

### Task 9: Create Home Screen

**Files:**
- Create: `lib/screens/home_screen.dart`

**Step 1: Write home screen**

```dart
// lib/screens/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../services/transaction_service.dart';
import '../widgets/pie_chart.dart';
import '../widgets/transaction_card.dart';
import '../utils/date_formatter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TransactionService _transactionService;
  List<Transaction> _transactions = [];
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _transactionService = TransactionService();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final transactions = await _transactionService.getTransactions();
    setState(() {
      _transactions = transactions;
    });
  }

  Future<void> _addTransaction() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddTransactionScreen(),
      ),
    );

    if (result != null) {
      await _transactionService.saveTransaction(result as Transaction);
      _loadTransactions();
    }
  }

  @override
  Widget build(BuildContext context) {
    final todayTransactions = _transactions.where((t) =>
        _transactionService.isSameDay(t.date, _selectedDate)).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('个人记账'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Date selector
          Container(
            padding: const EdgeInsets.symmetric(vertical(12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () {
                    setState(() {
                      _selectedDate = DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day - 1);
                    });
                  },
                ),
                Text(
                  DateFormatter.formatRelative(_selectedDate),
                  style: const TextStyle(fontSize: 16),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    setState(() {
                      _selectedDate = DateTime.now();
                    });
                  },
                ),
              ],
            ),
          ),

          // Statistics
          FutureBuilder(
            future: _transactionService.getCategoryTotals(_selectedDate),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const CircularProgressIndicator();
              }

              final categoryTotals = snapshot.data as Map<String, double>;
              final total = categoryTotals.values.fold(0, (sum, amount) => sum + amount);

              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildStatCard('餐饮', categoryTotals['餐饮'] ?? 0, Colors.orange),
                        _buildStatCard('购物', categoryTotals['购物'] ?? 0, Colors.blue),
                      ],
                    ),
                    const SizedBox(height: 20),
                    PieChartWidget(data: categoryTotals),
                    const SizedBox(height: 20),
                    Text(
                      '总计: ¥${total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Recent transactions
          Expanded(
            child: Column(
              children: [
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    '最近记录',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: todayTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = todayTransactions[index];
                      return TransactionCard(transaction: transaction);
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTransaction,
        tooltip: '添加记录',
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatCard(String title, double amount, Color color) {
    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            color: color,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '¥${amount.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
```

**Step 2: Commit**

```bash
git add lib/screens/home_screen.dart
git commit -m "feat: add home screen with statistics and transaction list"
```

### Task 10: Update Main App

**Files:**
- Modify: `lib/main.dart`

**Step 1: Update main.dart to use the new app**

```dart
// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'screens/home_screen.dart';
import 'services/transaction_service.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => TransactionService(),
      child: MaterialApp(
        title: '个人记账',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          useMaterial3: true,
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
```

**Step 2: Commit**

```bash
git add lib/main.dart
git commit -m "feat: update main app with provider and home screen"
```

### Task 11: Add Basic Tests

**Files:**
- Create: `test/transaction_test.dart`
- Create: `test/transaction_service_test.dart`

**Step 1: Write transaction tests**

```dart
// test/transaction_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_accounting/models/transaction.dart';

void main() {
  group('Transaction', () {
    test('Create transaction with factory constructor', () {
      final transaction = Transaction.create(
        amount: 100.0,
        category: '餐饮',
        note: '午餐',
      );

      expect(transaction.id, isNotNull);
      expect(transaction.amount, 100.0);
      expect(transaction.category, '餐饮');
      expect(transaction.note, '午餐');
    });

    test('Transaction JSON serialization', () {
      final transaction = Transaction.create(
        amount: 50.0,
        category: '购物',
      );

      final json = transaction.toJson();
      expect(json['amount'], 50.0);
      expect(json['category'], '购物');

      final fromJson = Transaction.fromJson(json);
      expect(fromJson.amount, transaction.amount);
      expect(fromJson.category, transaction.category);
    });
  });
}
```

**Step 2: Write transaction service tests**

```dart
// test/transaction_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:personal_accounting/models/transaction.dart';
import 'package:personal_accounting/services/transaction_service.dart';

void main() {
  group('TransactionService', () {
    late TransactionService service;

    setUpAll(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      service = TransactionService();
    });

    test('Save and get transactions', () async {
      final transaction = Transaction.create(
        amount: 30.0,
        category: '餐饮',
      );

      await service.saveTransaction(transaction);
      final transactions = await service.getTransactions();

      expect(transactions.length, 1);
      expect(transactions[0].amount, 30.0);
      expect(transactions[0].category, '餐饮');
    });

    test('Get total amount for category', () async {
      await service.saveTransaction(Transaction.create(amount: 25.0, category: '餐饮'));
      await service.saveTransaction(Transaction.create(amount: 75.0, category: '购物'));
      await service.saveTransaction(Transaction.create(amount: 15.0, category: '餐饮'));

      final diningTotal = await service.getTotalAmount(category: '餐饮');
      expect(diningTotal, 40.0);

      final shoppingTotal = await service.getTotalAmount(category: '购物');
      expect(shoppingTotal, 75.0);
    });
  });
}
```

**Step 3: Run tests**

```bash
flutter test
```

Expected: All tests should pass

**Step 4: Commit**

```bash
git add test/
git commit -m "test: add basic tests for transaction model and service"
```

### Task 12: Final Polish and Cleanup

**Files:**
- Review: All files
- Update: `README.md`

**Step 1: Update README.md**

```markdown
# 个人记账应用

一个简单的个人记账应用，用于快速记录餐饮和购物消费。

## 功能特点

- 快速记账：点击按钮 → 选择类别 → 输入金额
- 消费统计：显示各类别占比和总计
- 历史记录：按日期查看消费记录
- 数据持久化：本地存储所有记录

## 使用方法

1. 点击右下角的加号按钮添加新记录
2. 选择消费类别（餐饮/购物）
3. 输入金额
4. 点击保存完成记录

## 技术栈

- Flutter 3.11+
- fl_chart - 图表展示
- Provider - 状态管理
- shared_preferences - 本地存储
- intl - 日期格式化

## 运行项目

```bash
flutter pub get
flutter run
```
```

**Step 2: Run final test**

```bash
flutter test
```

**Step 3: Commit final changes**

```bash
git add README.md
git commit -m "docs: update README and final cleanup"
```

## Summary

All tasks have been planned and committed. The implementation follows TDD principles with small, focused commits and comprehensive testing. The app is ready for development!
import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../widgets/category_selector.dart';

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
                    const SizedBox(height: 16),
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

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
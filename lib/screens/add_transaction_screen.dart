import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../models/transaction.dart';
import '../models/category.dart';

class AddTransactionScreen extends StatefulWidget {
  const AddTransactionScreen({super.key});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  Category? _selectedCategory;
  double _amount = 0.0;
  final TextEditingController _amountController = TextEditingController();
  final List<String> _quickAmounts = ['10', '50', '100'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Transaction'),
      ),
      body: Consumer<TransactionProvider>(
        builder: (context, transactionProvider, child) {
          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_selectedCategory == null)
                  _buildCategorySelector(transactionProvider)
                else
                  _buildAmountInput(transactionProvider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategorySelector(TransactionProvider transactionProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Select Category',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: transactionProvider.categories.map((category) {
            return ChoiceChip(
              label: Text(category.name),
              selected: _selectedCategory == category,
              onSelected: (selected) {
                setState(() {
                  _selectedCategory = selected ? category : null;
                });
              },
              selectedColor: category.color,
              backgroundColor: category.color.withOpacity(0.3),
              labelStyle: TextStyle(
                color: selected ? Colors.white : category.color,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildAmountInput(TransactionProvider transactionProvider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () {
                setState(() {
                  _selectedCategory = null;
                  _amount = 0.0;
                  _amountController.clear();
                });
              },
            ),
            const SizedBox(width: 8),
            Text(
              'Enter Amount',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          _selectedCategory!.name,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: _selectedCategory!.color,
          ),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _amountController,
          keyboardType: TextInputType.numberWithOptions(decimal: true),
          style: const TextStyle(fontSize: 32),
          decoration: const InputDecoration(
            hintText: '0.00',
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
          ),
          onChanged: (value) {
            setState(() {
              _amount = double.tryParse(value) ?? 0.0;
            });
          },
        ),
        const SizedBox(height: 24),
        Text(
          'Quick Amounts',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8.0,
          runSpacing: 8.0,
          children: _quickAmounts.map((amount) {
            return OutlinedButton(
              onPressed: () {
                setState(() {
                  _amount = double.parse(amount);
                  _amountController.text = amount;
                });
              },
              child: Text('\$${amount}'),
            );
          }).toList(),
        ),
        const SizedBox(height: 32),
        ElevatedButton(
          onPressed: () {
            _saveTransaction(transactionProvider);
          },
          child: const Text('Save Transaction'),
        ),
      ],
    );
  }

  void _saveTransaction(TransactionProvider transactionProvider) {
    if (_selectedCategory == null || _amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category and enter an amount'),
        ),
      );
      return;
    }

    final transaction = Transaction(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      type: _selectedCategory!.type,
      amount: _amount,
      description: _selectedCategory!.name,
      date: DateTime.now(),
      category: _selectedCategory!,
    );

    transactionProvider.addTransaction(transaction);

    // Reset form
    setState(() {
      _selectedCategory = null;
      _amount = 0.0;
      _amountController.clear();
    });

    // Navigate back
    Navigator.pop(context);
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}
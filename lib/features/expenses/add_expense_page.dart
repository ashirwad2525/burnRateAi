import 'package:flutter/material.dart';
import '../../models/expense_model.dart';
import '../../services/expense_service.dart';
import '../../core/theme/app_colors.dart';

class AddExpensePage extends StatefulWidget {
  const AddExpensePage({super.key});

  @override
  State<AddExpensePage> createState() => _AddExpensePageState();
}

class _AddExpensePageState extends State<AddExpensePage> {
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  String selectedCategory = 'Food';

  void _saveExpense() {
    if (_titleController.text.isEmpty ||
        _amountController.text.isEmpty) {
      return;
    }

    final expense = Expense(
      id: DateTime.now().toString(),
      title: _titleController.text,
      amount: double.tryParse(_amountController.text) ?? 0,
      date: DateTime.now(),
      category: selectedCategory,
    );

    ExpenseService.addExpense(expense);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Expense')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷 Title
            _textInput(
              controller: _titleController,
              hint: 'Title (e.g. Lunch, Uber)',
            ),

            // 💰 Amount (auto focus)
            _amountInput(),

            // ⚡ Quick amount chips
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              children: [100, 500, 1000, 2000].map((value) {
                return ChoiceChip(
                  label: Text('₹$value'),
                  selected: false,
                  onSelected: (_) {
                    _amountController.text = value.toString();
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 24),

            // 🗂 Category selection
            const Text(
              'Category',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              children: [
                _categoryChip('Food', Icons.fastfood),
                _categoryChip('Travel', Icons.directions_car),
                _categoryChip('Shopping', Icons.shopping_bag),
                _categoryChip('Bills', Icons.receipt_long),
                _categoryChip('Other', Icons.more_horiz),
              ],
            ),

            const SizedBox(height: 32),

            // 💾 Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saveExpense,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.all(14),
                ),
                child: const Text('Save Expense'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ================= INPUT WIDGETS =================

  Widget _textInput({
    required TextEditingController controller,
    required String hint,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          filled: true,
          fillColor: AppColors.card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _amountInput() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: _amountController,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          prefixText: '₹ ',
          hintText: 'Amount',
          filled: true,
          fillColor: AppColors.card,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _categoryChip(String label, IconData icon) {
    final isSelected = selectedCategory == label;

    return ChoiceChip(
      selected: isSelected,
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 6),
          Text(label),
        ],
      ),
      onSelected: (_) {
        setState(() {
          selectedCategory = label;
        });
      },
    );
  }
}

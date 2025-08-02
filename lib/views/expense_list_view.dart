import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/home_controller.dart';
import '../controllers/settings_controller.dart';
import '../models/expense.dart';
import 'edit_expense_view.dart';
import 'add_expense_view.dart';

class ExpenseListView extends StatelessWidget {
  final HomeController controller;
  ExpenseListView({required this.controller});

  static const Color ivory = Color(0xFFFFF8E1);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color mediumGray = Color(0xFFEEEEEE);
  static const Color darkGray = Color(0xFF757575);

  List<String> get categories {
    final cats = controller.expenses.map((e) => e.category).toSet().toList();
    cats.addAll(['General', 'Food', 'Transport', 'Shopping', 'Bills', 'Other']);
    return cats.toSet().toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ivory,
      appBar: AppBar(
        title: Text('Expenses', style: TextStyle(color: SettingsController.primaryGreen, fontWeight: FontWeight.bold)),
        backgroundColor: ivory,
        iconTheme: IconThemeData(color: SettingsController.primaryGreen),
        elevation: 0,
      ),
      body: Container(
        color: lightGray,
        child: ListView.builder(
          itemCount: controller.expenses.length,
          itemBuilder: (context, index) {
            final expense = controller.expenses[index];
            return Card(
              color: mediumGray,
              margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                title: Text(expense.title, style: TextStyle(color: darkGray, fontWeight: FontWeight.bold)),
                subtitle: Text('${expense.category} • ${expense.date.day}/${expense.date.month}/${expense.date.year}', style: TextStyle(color: darkGray)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${expense.amount.toStringAsFixed(2)}', style: TextStyle(color: SettingsController.primaryGreen, fontWeight: FontWeight.bold)),
                    SizedBox(width: 12),
                    IconButton(
                      icon: Icon(Icons.delete, color: Colors.redAccent),
                      tooltip: 'Delete',
                      onPressed: () async {
                        final settingsController = Provider.of<SettingsController>(context, listen: false);
                        final key = settingsController.encryptionKey;
                        if (key == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Encryption key not found. Set a PIN in Settings.')),
                          );
                          return;
                        }
                        await controller.deleteExpense(index, key);
                      },
                    ),
                  ],
                ),
                onTap: () {
                  // ...existing code...
                },
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'expenseListFAB', // Unique tag to avoid Hero conflicts
        backgroundColor: SettingsController.primaryGreen,
        child: Icon(Icons.file_download, color: ivory),
        onPressed: () {
          // ...existing code...
        },
      ),
    );
  }
}

class ExpenseCard extends StatelessWidget {
  final Expense expense;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  const ExpenseCard({required this.expense, required this.onEdit, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: ListTile(
        title: Text(expense.title),
        subtitle: Text('${expense.category} | ${expense.date.day}/${expense.date.month}/${expense.date.year}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('₹${expense.amount.toStringAsFixed(2)}'),
            IconButton(
              icon: Icon(Icons.edit, color: Colors.blue),
              tooltip: 'Edit',
              onPressed: onEdit,
            ),
            IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              tooltip: 'Delete',
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}

class _EditExpenseDialog extends StatefulWidget {
  final HomeController controller;
  final Expense expense;
  final int index;
  final List<String> categories;
  const _EditExpenseDialog({required this.controller, required this.expense, required this.index, required this.categories});

  @override
  State<_EditExpenseDialog> createState() => _EditExpenseDialogState();
}

class _EditExpenseDialogState extends State<_EditExpenseDialog> {
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late String _selectedCategory;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.expense.title);
    _amountController = TextEditingController(text: widget.expense.amount.toString());
    _selectedCategory = widget.expense.category;
    _selectedDate = widget.expense.date;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Edit Expense'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _titleController,
              decoration: InputDecoration(labelText: 'Title'),
            ),
            SizedBox(height: 8),
            TextField(
              controller: _amountController,
              decoration: InputDecoration(labelText: 'Amount'),
              keyboardType: TextInputType.number,
            ),
            SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedCategory,
              decoration: InputDecoration(labelText: 'Category'),
              items: widget.categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat))).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedCategory = value!;
                });
              },
            ),
            SizedBox(height: 8),
            Row(
              children: [
                Text('Date: ${_selectedDate.toLocal().toString().split(' ')[0]}'),
                Spacer(),
                TextButton(
                  child: Text('Pick Date'),
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) {
                      setState(() {
                        _selectedDate = picked;
                      });
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          child: Text('Cancel'),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          child: Text('Update'),
          onPressed: () {
            final updatedExpense = Expense(
              id: widget.expense.id,
              title: _titleController.text,
              amount: double.tryParse(_amountController.text) ?? widget.expense.amount,
              date: _selectedDate,
              category: _selectedCategory,
            );
            widget.controller.expenses[widget.index] = updatedExpense;
            widget.controller.notifyListeners();
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

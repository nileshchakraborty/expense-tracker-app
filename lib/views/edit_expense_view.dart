import 'package:flutter/material.dart';
import '../controllers/home_controller.dart';
import '../models/expense.dart';
import '../controllers/settings_controller.dart';

class EditExpenseView extends StatefulWidget {
  final HomeController controller;
  final Expense expense;
  final int index;
  EditExpenseView({required this.controller, required this.expense, required this.index});

  @override
  State<EditExpenseView> createState() => _EditExpenseViewState();
}

class _EditExpenseViewState extends State<EditExpenseView> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _titleController;
  late TextEditingController _amountController;
  late String _selectedCategory;
  late DateTime _selectedDate;

  static const Color ivory = Color(0xFFFFF8E1);
  static const Color lightGray = Color(0xFFF5F5F5);
  static const Color mediumGray = Color(0xFFEEEEEE);
  static const Color darkGray = Color(0xFF757575);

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
      backgroundColor: ivory,
      title: Text('Edit Expense', style: TextStyle(color: SettingsController.primaryGreen, fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: InputDecoration(
                  labelText: 'Title',
                  filled: true,
                  fillColor: lightGray,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: mediumGray)),
                ),
                validator: (value) => value == null || value.isEmpty ? 'Enter title' : null,
              ),
              SizedBox(height: 8),
              TextFormField(
                controller: _amountController,
                decoration: InputDecoration(
                  labelText: 'Amount',
                  filled: true,
                  fillColor: lightGray,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: mediumGray)),
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value == null || double.tryParse(value) == null ? 'Enter valid amount' : null,
              ),
              SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Category',
                  filled: true,
                  fillColor: lightGray,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: mediumGray)),
                ),
                items: ['General', 'Food', 'Transport', 'Shopping', 'Bills', 'Other']
                    .map((cat) => DropdownMenuItem(value: cat, child: Text(cat, style: TextStyle(color: darkGray))))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value!;
                  });
                },
              ),
              SizedBox(height: 8),
              Row(
                children: [
                  Text('Date: ${_selectedDate.toLocal().toString().split(' ')[0]}', style: TextStyle(color: darkGray)),
                  Spacer(),
                  TextButton(
                    child: Text('Pick Date', style: TextStyle(color: SettingsController.primaryGreen)),
                    style: TextButton.styleFrom(backgroundColor: lightGray),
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
      ),
      actions: [
        TextButton(
          child: Text('Cancel', style: TextStyle(color: SettingsController.primaryGreen)),
          style: TextButton.styleFrom(backgroundColor: lightGray),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          child: Text('Update', style: TextStyle(color: SettingsController.primaryGreen, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(backgroundColor: ivory),
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              final updatedExpense = Expense(
                id: widget.expense.id,
                title: _titleController.text,
                amount: double.parse(_amountController.text),
                date: _selectedDate,
                category: _selectedCategory,
              );
              widget.controller.expenses[widget.index] = updatedExpense;
              widget.controller.notifyListeners();
              Navigator.of(context).pop();
            }
          },
        ),
      ],
    );
  }
}

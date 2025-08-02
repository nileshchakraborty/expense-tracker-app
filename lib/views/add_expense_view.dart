import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import '../controllers/home_controller.dart';
import '../controllers/expense_controller.dart';
import '../controllers/settings_controller.dart';
import '../models/expense.dart';
import '../services/encryption_service.dart';

// Color constants for use throughout the file
const Color ivory = Color(0xFFFFF8E1);
const Color lightGray = Color(0xFFF5F5F5);
const Color mediumGray = Color(0xFFEEEEEE);
const Color darkGray = Color(0xFF757575);

class AddExpenseView extends StatefulWidget {
  final HomeController controller;
  final ExpenseController expenseController = ExpenseController();
  AddExpenseView({required this.controller});

  @override
  State<AddExpenseView> createState() => _AddExpenseViewState();
}

class _AddExpenseViewState extends State<AddExpenseView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  List<String> _categories = ['General', 'Food', 'Transport', 'Shopping', 'Bills', 'Other'];
  String _selectedCategory = 'General';
  DateTime _selectedDate = DateTime.now();
  final ScrollController _scrollController = ScrollController();

  Future<encrypt.Key?> _getEncryptionKey(BuildContext context) async {
    final settingsController = Provider.of<SettingsController>(context, listen: false);
    var key = settingsController.encryptionKey;
    if (key == null) {
      await settingsController.updateEncryptionKey();
      key = settingsController.encryptionKey;
    }
    return key;
  }

  Future<void> _showEncryptionKeyDialog(BuildContext context) async {
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Encryption Key Not Found'),
        content: Text('Please set a PIN in Settings to enable expense encryption.'),
        actions: [
          TextButton(
            child: Text('Go to Settings'),
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).pushNamed('/settings');
            },
          ),
          TextButton(
            child: Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    // Prepopulate categories from existing expenses
    final allCats = widget.controller.expenses.map((e) => e.category).toSet();
    for (var cat in allCats) {
      if (!_categories.contains(cat)) _categories.add(cat);
    }
    // Removed direct assignment to _expenses
  }

  void _showAddCategoryDialog() {
    showDialog(
      context: context,
      builder: (context) => _AddCategoryDialog(
        controller: widget.expenseController,
        // Removed categories: _categories,
        onAdd: (newCat) {
          final valid = widget.expenseController.addCategory(newCat);
          if (!valid) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Category already exists or is invalid!')),
            );
            return;
          }
          setState(() {
            final normalized = widget.expenseController.normalizeCategory(newCat);
            _categories.add(normalized);
            _selectedCategory = normalized;
          });
        },
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      elevation: 8,
      backgroundColor: ivory,
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Add Expense', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold, fontSize: 22, color: SettingsController.primaryGreen)),
                SizedBox(height: 20),
                TextFormField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    labelText: 'Title',
                    prefixIcon: Icon(Icons.title, color: SettingsController.primaryGreen),
                    filled: true,
                    fillColor: lightGray,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: mediumGray)),
                  ),
                  validator: (value) => value == null || value.isEmpty ? 'Enter title' : null,
                ),
                SizedBox(height: 16),
                TextFormField(
                  controller: _amountController,
                  decoration: InputDecoration(
                    labelText: 'Amount',
                    prefixIcon: Icon(Icons.attach_money, color: SettingsController.primaryGreen),
                    filled: true,
                    fillColor: lightGray,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: mediumGray)),
                  ),
                  keyboardType: TextInputType.number,
                  validator: (value) => value == null || double.tryParse(value) == null ? 'Enter valid amount' : null,
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: InputDecoration(
                          labelText: 'Category',
                          prefixIcon: Icon(Icons.category, color: SettingsController.primaryGreen),
                          filled: true,
                          fillColor: lightGray,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: mediumGray)),
                        ),
                        items: _categories.map((cat) => DropdownMenuItem(value: cat, child: Text(cat, style: TextStyle(color: darkGray)))).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value!;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Select a category';
                          }
                          if (!widget.expenseController.addCategory(value)) {
                            return 'Category already exists or is invalid!';
                          }
                          return null;
                        },
                      ),
                    ),
                    SizedBox(width: 8),
                    IconButton(
                      icon: Icon(Icons.add_circle, color: SettingsController.primaryGreen, size: 28),
                      tooltip: 'Add Category',
                      onPressed: _showAddCategoryDialog,
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.calendar_today, size: 20, color: SettingsController.primaryGreen),
                    SizedBox(width: 8),
                    Text('Date:', style: TextStyle(fontWeight: FontWeight.w500, color: darkGray)),
                    SizedBox(width: 8),
                    Text('${_selectedDate.toLocal().toString().split(' ')[0]}', style: TextStyle(fontSize: 16, color: darkGray)),
                    Spacer(),
                    TextButton.icon(
                      icon: Icon(Icons.edit_calendar, color: SettingsController.primaryGreen),
                      label: Text('Pick', style: TextStyle(color: SettingsController.primaryGreen)),
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        backgroundColor: lightGray,
                        foregroundColor: SettingsController.primaryGreen,
                      ),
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
                SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      child: Text('Cancel', style: TextStyle(color: SettingsController.primaryGreen, fontWeight: FontWeight.w500)),
                      style: TextButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        backgroundColor: lightGray,
                        padding: EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                      ),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                    SizedBox(width: 12),
                    ElevatedButton.icon(
                      icon: Icon(Icons.save, color: SettingsController.primaryGreen),
                      label: Text('Add', style: TextStyle(fontWeight: FontWeight.bold, color: SettingsController.primaryGreen)),
                      style: ElevatedButton.styleFrom(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        backgroundColor: ivory,
                        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        elevation: 4,
                      ),
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          final newExpense = Expense(
                            id: DateTime.now().millisecondsSinceEpoch.toString(),
                            title: _titleController.text,
                            amount: double.parse(_amountController.text),
                            date: _selectedDate,
                            category: _selectedCategory,
                          );
                          final key = await _getEncryptionKey(context);
                          if (key == null) {
                            await _showEncryptionKeyDialog(context);
                            return;
                          }
                          widget.controller.addExpense(newExpense, key);
                          Navigator.of(context).pop();
                          Future.delayed(Duration(milliseconds: 100), () {
                            showDialog(
                              context: context,
                              builder: (context) => _ChartAndTableDialog(controller: widget.controller),
                            );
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
      ),
    );
  }
}

class _ChartAndTableDialog extends StatelessWidget {
  final HomeController controller;
  const _ChartAndTableDialog({required this.controller});

  @override
  Widget build(BuildContext context) {
    final ScrollController _scrollController = ScrollController();
    return AlertDialog(
      backgroundColor: ivory,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      elevation: 12,
      title: Padding(
        padding: const EdgeInsets.only(top: 12.0, left: 8.0, bottom: 8.0),
        child: Text('Expenses Overview', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 28, color: SettingsController.primaryGreen)),
      ),
      content: SizedBox(
        width: 500,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              decoration: BoxDecoration(
                color: lightGray,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: mediumGray, blurRadius: 12, offset: Offset(0, 4))],
              ),
              padding: EdgeInsets.all(16),
              child: SizedBox(height: 180, child: _PieChartWidget(controller: controller)),
            ),
            SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: mediumGray,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [BoxShadow(color: lightGray, blurRadius: 8, offset: Offset(0, 2))],
              ),
              padding: EdgeInsets.all(8),
              child: SizedBox(height: 180, child: _ExpenseTableWidget(controller: controller, scrollController: _scrollController)),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          child: Text('Close', style: TextStyle(color: SettingsController.primaryGreen, fontWeight: FontWeight.bold)),
          style: TextButton.styleFrom(
            backgroundColor: lightGray,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ],
    );
  }
}

class _PieChartWidget extends StatelessWidget {
  final HomeController controller;
  static final List<Color> _defaultColors = [
    Colors.orange,
    Colors.blue,
    Colors.purple,
    Colors.red,
    Colors.green,
    Colors.indigo,
    Colors.teal,
    Colors.pink,
    Colors.brown,
    Colors.cyan,
    Colors.amber,
    Colors.deepOrange,
    Colors.deepPurple,
    Colors.lime,
    Colors.lightBlue,
    Colors.lightGreen,
    Colors.yellow,
    Colors.grey,
  ];
  static final Map<String, Color> _categoryColors = {};

  const _PieChartWidget({required this.controller});

  Color _getCategoryColor(String category) {
    if (_categoryColors.containsKey(category)) {
      return _categoryColors[category]!;
    }
    // Assign a new color not already used
    final usedColors = _categoryColors.values.toSet();
    final availableColors = _defaultColors.where((c) => !usedColors.contains(c)).toList();
    final color = availableColors.isNotEmpty
      ? availableColors.first
      : Colors.primaries[(usedColors.length) % Colors.primaries.length];
    _categoryColors[category] = color;
    return color;
  }

  @override
  Widget build(BuildContext context) {
    final expenses = controller.expenses;
    final hasData = expenses.isNotEmpty && expenses.any((e) => e.amount > 0);
    if (!hasData) {
      return Center(child: Text('No expense data available for chart', style: TextStyle(color: darkGray)));
    }
    Map<String, double> dataMap = {};
    for (var expense in expenses) {
      if (expense.amount > 0) {
        dataMap[expense.category] = (dataMap[expense.category] ?? 0) + expense.amount;
      }
    }
    if (dataMap.isEmpty) {
      return Center(child: Text('No expense data available for chart', style: TextStyle(color: darkGray)));
    }
    final sections = dataMap.entries.map((entry) {
      final color = _getCategoryColor(entry.key);
      return PieChartSectionData(
        value: entry.value,
        title: entry.key,
        color: color,
        radius: 70,
        titleStyle: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white, shadows: [Shadow(color: Colors.black26, blurRadius: 4)]),
      );
    }).toList();
    return PieChart(
      PieChartData(
        sections: sections,
        sectionsSpace: 4,
        centerSpaceRadius: 48,
        borderData: FlBorderData(show: false),
      ),
    );
  }
}

class _ExpenseTableWidget extends StatelessWidget {
  final HomeController controller;
  final ScrollController scrollController;
  const _ExpenseTableWidget({required this.controller, required this.scrollController});

  @override
  Widget build(BuildContext context) {
    final expenses = controller.expenses;
    final hasData = expenses.isNotEmpty && expenses.any((e) => e.amount > 0);
    if (!hasData) {
      return Center(child: Text('No expense data available for table', style: TextStyle(color: darkGray)));
    }
    return Material(
      color: mediumGray,
      surfaceTintColor: lightGray,
      elevation: 2,
      borderRadius: BorderRadius.circular(18),
      child: Container(
        decoration: BoxDecoration(
          color: mediumGray,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: lightGray,
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Scrollbar(
          thumbVisibility: true,
          controller: scrollController,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            controller: scrollController,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Title', style: TextStyle(color: darkGray, fontWeight: FontWeight.bold, fontSize: 16))),
                DataColumn(label: Text('Amount', style: TextStyle(color: darkGray, fontWeight: FontWeight.bold, fontSize: 16))),
                DataColumn(label: Text('Date', style: TextStyle(color: darkGray, fontWeight: FontWeight.bold, fontSize: 16))),
                DataColumn(label: Text('Category', style: TextStyle(color: darkGray, fontWeight: FontWeight.bold, fontSize: 16))),
                DataColumn(label: Text('Delete', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 16))),
              ],
              rows: expenses.where((e) => e.amount > 0).map((expense) {
                final index = controller.expenses.indexOf(expense);
                return DataRow(
                  color: MaterialStateProperty.resolveWith<Color?>((states) {
                    if (states.contains(MaterialState.selected)) {
                      return Colors.grey[200];
                    }
                    return Colors.grey[50];
                  }),
                  cells: [
                    DataCell(Text(expense.title, style: TextStyle(color: Colors.black87, fontSize: 15))),
                    DataCell(Text(expense.amount.toStringAsFixed(2), style: TextStyle(color: Colors.black87, fontSize: 15))),
                    DataCell(Text('${expense.date.day}/${expense.date.month}/${expense.date.year}', style: TextStyle(color: Colors.black87, fontSize: 15))),
                    DataCell(Text(expense.category, style: TextStyle(color: Colors.black87, fontSize: 15))),
                    DataCell(IconButton(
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
                    )),
                  ],
                );
              }).toList(),
              dataRowMinHeight: 48,
              dataRowMaxHeight: 56,
              headingRowColor: MaterialStateProperty.all(Colors.grey[100]),
              dividerThickness: 1.2,
              showCheckboxColumn: false,
            ),
          ),
        ),
      ),
    );
  }
}

class _AddCategoryDialog extends StatefulWidget {
  final ExpenseController controller;
  final Function(String) onAdd;
  const _AddCategoryDialog({required this.controller, required this.onAdd});

  @override
  State<_AddCategoryDialog> createState() => _AddCategoryDialogState();
}

class _AddCategoryDialogState extends State<_AddCategoryDialog> {
  final _controller = TextEditingController();
  String? _error;
  bool _canSave = false;

  void _validate(String value) {
    final error = widget.controller.validateCategory(value);
    if (error != null) {
      setState(() {
        _error = error;
        _canSave = false;
        if (error == 'Category already exists or invalid') {
          _controller.clear();
        }
      });
    } else {
      setState(() {
        _error = null;
        _canSave = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: ivory,
      title: Text('Add New Category', style: TextStyle(color: SettingsController.primaryGreen)),
      content: TextField(
        controller: _controller,
        decoration: InputDecoration(
          labelText: 'Category Name',
          errorText: _error,
          filled: true,
          fillColor: lightGray,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: mediumGray)),
        ),
        onChanged: (value) {
          try {
            _validate(value);
          } catch (e) {
            print('[AddCategoryDialog] Validation error: $e');
            setState(() {
              _error = 'Unexpected error occurred';
              _canSave = false;
            });
          }
        },
      ),
      actions: [
        TextButton(
          child: Text('Cancel', style: TextStyle(color: SettingsController.primaryGreen)),
          style: TextButton.styleFrom(backgroundColor: lightGray),
          onPressed: () => Navigator.of(context).pop(),
        ),
        ElevatedButton(
          child: Text('Add', style: TextStyle(color: SettingsController.primaryGreen, fontWeight: FontWeight.bold)),
          style: ElevatedButton.styleFrom(backgroundColor: ivory),
          onPressed: _canSave
              ? () {
                  try {
                    final value = _controller.text.trim();
                    widget.onAdd(value);
                    Navigator.of(context).pop();
                  } catch (e) {
                    print('[AddCategoryDialog] Failed to add category: $e');
                    setState(() {
                      _error = 'Failed to add category';
                    });
                  }
                }
              : null,
        ),
      ],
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
            // Removed notifyListeners();
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }
}

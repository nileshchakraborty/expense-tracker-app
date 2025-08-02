import '../models/expense.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

class ExpenseController {
  List<Expense> _expenses = [];

  List<Expense> get expenses => _expenses;

  Future<void> loadExpensesFromJson(String assetPath) async {
    try {
      final jsonString = await rootBundle.loadString(assetPath);
      final List<dynamic> jsonList = json.decode(jsonString);
      _expenses = jsonList.map((e) => Expense(
        id: e['id'],
        title: e['title'],
        amount: (e['amount'] as num).toDouble(),
        date: DateTime.parse(e['date']),
        category: e['category'],
      )).toList();
    } catch (e) {
      _expenses = [];
    }
  }

  void addExpense(Expense expense) {
    _expenses.add(expense);
  }

  void updateExpense(int index, Expense expense) {
    if (index >= 0 && index < _expenses.length) {
      _expenses[index] = expense;
    }
  }

  void deleteExpense(int index) {
    if (index >= 0 && index < _expenses.length) {
      _expenses.removeAt(index);
    }
  }

  Map<String, double> getCategoryTotals() {
    final Map<String, double> dataMap = {};
    for (var expense in _expenses) {
      dataMap[expense.category] = (dataMap[expense.category] ?? 0) + expense.amount;
    }
    return dataMap;
  }

  List<String> getUsedCategories() {
    return _expenses.map((e) => e.category).toSet().toList();
  }

  String normalizeCategory(String category) {
    final trimmed = category.trim();
    if (trimmed.isEmpty) return '';
    return trimmed[0].toUpperCase() + trimmed.substring(1);
  }

  bool categoryExists(String category) {
    final normalized = normalizeCategory(category);
    return _expenses.any((e) => normalizeCategory(e.category) == normalized);
  }

  bool addCategory(String category) {
    final normalized = normalizeCategory(category);
    if (normalized.isEmpty || categoryExists(normalized)) {
      return false;
    }
    // This method only validates, actual category addition is handled via Expense addition
    return true;
  }

  String? validateCategory(String value) {
    try {
      if (value.trim().isEmpty) {
        return 'Enter a category name';
      } else if (!addCategory(value)) {
        return 'Category already exists or invalid';
      }
      return null;
    } catch (e) {
      print('[ExpenseController] Category validation error: $e');
      return 'Validation failed';
    }
  }

  void addExpenseSafe(Expense expense) {
    try {
      addExpense(expense);
    } catch (e) {
      print('[ExpenseController] Failed to add expense: $e');
    }
  }

  void updateExpenseSafe(int index, Expense expense) {
    try {
      updateExpense(index, expense);
    } catch (e) {
      print('[ExpenseController] Failed to update expense: $e');
    }
  }

  void deleteExpenseSafe(int index) {
    try {
      deleteExpense(index);
    } catch (e) {
      print('[ExpenseController] Failed to delete expense: $e');
    }
  }
}

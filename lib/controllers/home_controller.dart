import 'dart:convert';
import '../models/expense.dart';
import '../services/storage_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:encrypt/encrypt.dart' as encrypt;

class HomeController extends ChangeNotifier {
  final StorageService _storageService = StorageService();
  List<Expense> _expenses = [];
  bool _isLoading = true;

  List<Expense> get expenses => _expenses;
  bool get isLoading => _isLoading;

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();
    try {
      final jsonString = await rootBundle.loadString('assets/dummy_expenses.json');
      final List<dynamic> jsonList = json.decode(jsonString);
      _expenses = jsonList.map((e) => Expense(
        id: e['id'],
        title: e['title'],
        amount: (e['amount'] as num).toDouble(),
        date: DateTime.parse(e['date']),
        category: e['category'],
      )).toList();
    } catch (e) {
      // fallback to hardcoded if file not found
      _expenses = [];
    }
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense(Expense expense, encrypt.Key key) async {
    _expenses.add(expense);
    await _storageService.saveExpenses(_expenses, key);
    notifyListeners();
  }

  Future<void> deleteExpense(int index, encrypt.Key key) async {
    _expenses.removeAt(index);
    await _storageService.saveExpenses(_expenses, key);
    notifyListeners();
  }
}

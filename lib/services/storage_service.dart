import 'dart:convert';
import 'dart:io';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:encrypt/encrypt.dart' as enc;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../models/expense.dart';
import 'encryption_service.dart';

class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  final EncryptionService _encryptionService = EncryptionService();

  Future<String> _getAppDataPath() async {
    if (kIsWeb) {
      // Web: path not needed, use shared_preferences
      return 'web_shared_preferences';
    }
    final dir = await getApplicationDocumentsDirectory();
    final appDataPath = join(dir.path, 'app', 'data');
    await Directory(appDataPath).create(recursive: true);
    return appDataPath;
  }

  String expensesToJson(List<Expense> expenses) {
    final list = expenses.map((e) => e.toJson()).toList();
    return jsonEncode(list);
  }

  Future<void> saveEncryptedJson(String jsonData, enc.Key key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final encryptedData = _encryptionService.encrypt(jsonData, key);
      await prefs.setString('expenses_backup_json_enc', encryptedData);
      return;
    }
    final appDataPath = await _getAppDataPath();
    final encryptedData = _encryptionService.encrypt(jsonData, key);
    final file = File(join(appDataPath, 'expenses_backup.json.enc'));
    await file.writeAsString(encryptedData);
  }

  Future<String?> readEncryptedJson(enc.Key key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final encryptedData = prefs.getString('expenses_backup_json_enc');
      if (encryptedData == null) return null;
      return _encryptionService.decrypt(encryptedData, key);
    }
    final appDataPath = await _getAppDataPath();
    final file = File(join(appDataPath, 'expenses_backup.json.enc'));
    if (!file.existsSync()) return null;
    final encryptedData = await file.readAsString();
    return _encryptionService.decrypt(encryptedData, key);
  }

  Future<void> deleteEncryptedJson() async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('expenses_backup_json_enc');
      return;
    }
    final appDataPath = await _getAppDataPath();
    final file = File(join(appDataPath, 'expenses_backup.json.enc'));
    if (file.existsSync()) {
      await file.delete();
    }
  }

  Future<String> _getFilePath() async {
    if (kIsWeb) {
      return 'web_shared_preferences';
    }
    final directory = await getApplicationDocumentsDirectory();
    return '${directory.path}/secure_expenses.json';
  }

  Future<void> saveExpenses(List<Expense> expenses, enc.Key key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final jsonData = jsonEncode(expenses.map((e) => e.toJson()).toList());
      final encryptedData = _encryptionService.encrypt(jsonData, key);
      await prefs.setString('secure_expenses_json', encryptedData);
      return;
    }
    final path = await _getFilePath();
    final jsonData = jsonEncode(expenses.map((e) => e.toJson()).toList());
    final encryptedData = _encryptionService.encrypt(jsonData, key);
    final file = File(path);
    await file.writeAsString(encryptedData);
  }

  Future<String?> readExpenses(enc.Key key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      final encryptedData = prefs.getString('secure_expenses_json');
      if (encryptedData == null) return null;
      return _encryptionService.decrypt(encryptedData, key);
    }
    final path = await _getFilePath();
    final file = File(path);
    if (!file.existsSync()) return null;
    final encryptedData = await file.readAsString();
    return _encryptionService.decrypt(encryptedData, key);
  }

  Future<void> deleteAllExpenses() async {
    final path = await _getFilePath();
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  }
}

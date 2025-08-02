import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import '../services/encryption_service.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';

class SettingsController extends ChangeNotifier {
  String? _pin;
  bool _biometricEnabled = false;
  encrypt.Key? _encryptionKey; // Use encrypt.Key from the encrypt package

  String? get pin => _pin;
  bool get biometricEnabled => _biometricEnabled;
  encrypt.Key? get encryptionKey => _encryptionKey;

  // Consistent green color for use across the app
  static const Color primaryGreen = Color(0xFF388E3C); // You can adjust this shade as needed
  static const Color lightGreen = Color(0xFFC8E6C9);
  static const Color accentGreen = Color(0xFF66BB6A);

  Future<void> setPin(String pin) async {
    try {
      _pin = pin;
      _encryptionKey = await EncryptionService().generateKey(userPin: pin);
      await updateEncryptionKey();
      notifyListeners();
    } catch (e) {
      print('[SettingsController] Failed to set PIN: $e');
    }
  }

  Future<void> enableBiometric(bool enable) async {
    try {
      _biometricEnabled = enable;
      notifyListeners();
    } catch (e) {
      print('[SettingsController] Failed to enable biometric: $e');
    }
  }

  Future<void> updateEncryptionKey() async {
    try {
      if (_pin != null) {
        _encryptionKey = await EncryptionService().generateKey(userPin: _pin);
      } else {
        _encryptionKey = await EncryptionService().generateKey();
      }
      notifyListeners();
    } catch (e) {
      print('[SettingsController] Failed to update encryption key: $e');
    }
  }

  Future<void> recreateEncryptedJson() async {
    try {
      final expenses = await DatabaseService().getExpenses();
      final json = StorageService().expensesToJson(expenses);
      final key = _encryptionKey ?? await EncryptionService().generateKey();
      await StorageService().saveEncryptedJson(json, key);
    } catch (e) {
      print('[SettingsController] Failed to recreate encrypted JSON: $e');
    }
  }

  Future<void> resetAppData() async {
    try {
      await DatabaseService().clearAll();
      await StorageService().deleteEncryptedJson();
      _pin = null;
      _biometricEnabled = false;
      _encryptionKey = null;
      notifyListeners();
    } catch (e) {
      print('[SettingsController] Failed to reset app data: $e');
    }
  }
}

import 'package:encrypt/encrypt.dart' as enc;
import 'dart:convert';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:crypto/crypto.dart';
import 'dart:typed_data';

class EncryptionService {
  static final EncryptionService _instance = EncryptionService._internal();
  factory EncryptionService() => _instance;
  EncryptionService._internal();

  Future<String> _getDeviceId() async {
    final deviceInfo = DeviceInfoPlugin();
    // Logging device id fetch
    print('[EncryptionService] Fetching device ID...');
    try {
      if (identical(0, 0.0)) { // crude check for web
        print('[EncryptionService] Running on web, using default device id');
        return 'web_device_id';
      }
      final androidInfo = await deviceInfo.androidInfo;
      print('[EncryptionService] Android device id: \\${androidInfo.id}');
      return androidInfo.id ?? 'default_android_id';
    } catch (e) {
      try {
        final iosInfo = await deviceInfo.iosInfo;
        print('[EncryptionService] iOS device id: \\${iosInfo.identifierForVendor}');
        return iosInfo.identifierForVendor ?? 'default_ios_id';
      } catch (e) {
        print('[EncryptionService] Device id fallback: default_device_id');
        return 'default_device_id';
      }
    }
  }

  Future<enc.Key> generateKey({String? userPin}) async {
    print('[EncryptionService] Generating key with userPin: $userPin');
    final deviceId = await _getDeviceId();
    final base = (userPin ?? '') + deviceId;
    final keyBytes = sha256.convert(utf8.encode(base)).bytes;
    print('[EncryptionService] Key generated for base: $base');
    return enc.Key(Uint8List.fromList(keyBytes));
  }

  String encrypt(String plainText, enc.Key key) {
    print('[EncryptionService] Encrypting text: $plainText');
    final iv = enc.IV.fromLength(16);
    final encrypter = enc.Encrypter(enc.AES(key));
    final encrypted = encrypter.encrypt(plainText, iv: iv).base64;
    print('[EncryptionService] Encrypted text: $encrypted');
    return encrypted;
  }

  String decrypt(String encrypted, enc.Key key) {
    print('[EncryptionService] Decrypting text: $encrypted');
    final iv = enc.IV.fromLength(16);
    final encrypter = enc.Encrypter(enc.AES(key));
    final decrypted = encrypter.decrypt64(encrypted, iv: iv);
    print('[EncryptionService] Decrypted text: $decrypted');
    return decrypted;
  }
}

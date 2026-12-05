import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PinSecurityService {
  static const String _pinHashKey = 'mot3lqat_pin_salted_hash_v2';
  final FlutterSecureStorage _secureStorage;

  PinSecurityService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  static String generateSalt([int length = 16]) {
    final rng = Random.secure();
    final bytes = List<int>.generate(length, (_) => rng.nextInt(256));
    return base64UrlEncode(bytes);
  }

  static String hashPin(String pin, String salt) {
    final digest = sha256.convert(utf8.encode('$salt:$pin'));
    return '$salt:${digest.toString()}';
  }

  static bool verifyPinHash(String pin, String storedValue) {
    final parts = storedValue.split(':');
    if (parts.length != 2) return false;
    final salt = parts[0];
    final expected = hashPin(pin, salt);
    if (expected.length != storedValue.length) return false;
    var diff = 0;
    for (var i = 0; i < expected.length; i++) {
      diff |= expected.codeUnitAt(i) ^ storedValue.codeUnitAt(i);
    }
    return diff == 0;
  }

  Future<bool> hasPin() async {
    final val = await _secureStorage.read(key: _pinHashKey);
    return val != null && val.contains(':');
  }

  Future<void> setPin(String pin) async {
    final salt = generateSalt();
    final saltedHash = hashPin(pin, salt);
    await _secureStorage.write(key: _pinHashKey, value: saltedHash);
  }

  Future<bool> verifyPin(String pin) async {
    final stored = await _secureStorage.read(key: _pinHashKey);
    if (stored == null) return false;
    return verifyPinHash(pin, stored);
  }
}

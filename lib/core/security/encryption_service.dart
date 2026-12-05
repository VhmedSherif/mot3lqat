import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:hive_flutter/hive_flutter.dart';

class EncryptionService {
  static const String _keyStorageName = 'mot3lqat_hive_aes256_key_v2';
  final FlutterSecureStorage _secureStorage;

  EncryptionService({FlutterSecureStorage? secureStorage})
      : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  Future<HiveAesCipher> getOrCreateCipher() async {
    final existing = await _secureStorage.read(key: _keyStorageName);
    if (existing != null && existing.isNotEmpty) {
      final decoded = base64Decode(existing);
      if (decoded.length == 32) {
        return HiveAesCipher(decoded);
      }
    }
    final generatedKey = Hive.generateSecureKey();
    await _secureStorage.write(
      key: _keyStorageName,
      value: base64Encode(Uint8List.fromList(generatedKey)),
    );
    return HiveAesCipher(generatedKey);
  }
}

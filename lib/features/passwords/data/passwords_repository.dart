import 'package:hive/hive.dart';

import '../../../core/security/encryption_service.dart';
import '../domain/password_entry.dart';

class PasswordsRepository {
  static const String boxName = 'passwords_vault_v2';

  final EncryptionService _encryptionService;

  PasswordsRepository({required EncryptionService encryptionService})
      : _encryptionService = encryptionService;

  Future<Box<dynamic>> _openBox() async {
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box<dynamic>(boxName);
    }
    final cipher = await _encryptionService.getOrCreateCipher();
    return Hive.openBox<dynamic>(boxName, encryptionCipher: cipher);
  }

  Future<List<PasswordEntry>> getAll() async {
    final box = await _openBox();
    final entries = box.values
        .whereType<Map<dynamic, dynamic>>()
        .map(PasswordEntry.fromMap)
        .toList();
    entries.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return entries;
  }

  Future<void> save(PasswordEntry entry) async {
    final box = await _openBox();
    await box.put(entry.id, entry.toMap());
  }

  Future<void> delete(String id) async {
    final box = await _openBox();
    await box.delete(id);
  }

  Future<void> clearAll() async {
    final box = await _openBox();
    await box.clear();
  }
}

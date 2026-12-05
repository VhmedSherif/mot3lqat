import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/security/encryption_service.dart';
import '../domain/identity_document.dart';

class IdentitiesRepository {
  static const String boxName = 'mot3lqat_identities_aes256_v2';
  final EncryptionService _encryptionService;
  final Uuid _uuid = const Uuid();
  Box<Map<dynamic, dynamic>>? _box;

  IdentitiesRepository({required EncryptionService encryptionService})
      : _encryptionService = encryptionService;

  Future<Box<Map<dynamic, dynamic>>> _getBox() async {
    if (_box != null && _box!.isOpen) return _box!;
    final cipher = await _encryptionService.getOrCreateCipher();
    _box = await Hive.openBox<Map<dynamic, dynamic>>(
      boxName,
      encryptionCipher: cipher,
    );
    return _box!;
  }

  Future<List<IdentityDocument>> getAll() async {
    final box = await _getBox();
    return box.values.map((m) => IdentityDocument.fromMap(m)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<IdentityDocument> addIdentity({
    required String fullName,
    required String documentNumber,
    required String documentType,
    required String countryName,
    String? expiryDate,
  }) async {
    final box = await _getBox();
    final id = _uuid.v4();
    final doc = IdentityDocument(
      id: id,
      fullName: fullName,
      documentNumber: documentNumber.trim(),
      documentType: documentType,
      countryName: countryName,
      expiryDate: expiryDate,
      createdAt: DateTime.now(),
    );
    await box.put(id, doc.toMap());
    return doc;
  }

  Future<void> deleteIdentity(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }
}

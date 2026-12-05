import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../../core/security/encryption_service.dart';
import '../domain/payment_card.dart';

class CardsRepository {
  static const String boxName = 'mot3lqat_cards_aes256_v2';
  final EncryptionService _encryptionService;
  final Uuid _uuid = const Uuid();
  Box<Map<dynamic, dynamic>>? _box;

  CardsRepository({required EncryptionService encryptionService})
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

  Future<List<PaymentCard>> getAll() async {
    final box = await _getBox();
    return box.values.map((m) => PaymentCard.fromMap(m)).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  Future<PaymentCard> addCard({
    required String holderName,
    required String cardNumber,
    required String expiryDate,
    String? cvv,
    required String bankName,
  }) async {
    final box = await _getBox();
    final id = _uuid.v4();
    final card = PaymentCard(
      id: id,
      holderName: holderName,
      cardNumber: cardNumber.replaceAll(RegExp(r'\D'), ''),
      expiryDate: expiryDate,
      cvv: (cvv != null && cvv.trim().isNotEmpty) ? cvv.trim() : null,
      bankName: bankName,
      createdAt: DateTime.now(),
    );
    await box.put(id, card.toMap());
    return card;
  }

  Future<void> deleteCard(String id) async {
    final box = await _getBox();
    await box.delete(id);
  }
}

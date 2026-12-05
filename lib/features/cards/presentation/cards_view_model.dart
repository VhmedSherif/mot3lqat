import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/security/clipboard_security_service.dart';
import '../data/cards_repository.dart';
import '../domain/payment_card.dart';

class CardsViewModel extends ChangeNotifier {
  final CardsRepository _repository;
  final ClipboardSecurityService _clipboardService;

  List<PaymentCard> _cards = [];
  final Map<String, Timer> _revealTimers = {};
  final Set<String> _revealedIds = {};

  CardsViewModel({
    required CardsRepository repository,
    required ClipboardSecurityService clipboardService,
  })  : _repository = repository,
        _clipboardService = clipboardService;

  List<PaymentCard> get cards => _cards;
  bool isRevealed(String id) => _revealedIds.contains(id);

  Future<void> loadCards() async {
    _cards = await _repository.getAll();
    notifyListeners();
  }

  Future<void> addCard({
    required String holderName,
    required String cardNumber,
    required String expiryDate,
    String? cvv,
    required String bankName,
  }) async {
    await _repository.addCard(
      holderName: holderName,
      cardNumber: cardNumber,
      expiryDate: expiryDate,
      cvv: cvv,
      bankName: bankName,
    );
    await loadCards();
  }

  Future<void> deleteCard(String id) async {
    _revealTimers[id]?.cancel();
    _revealedIds.remove(id);
    await _repository.deleteCard(id);
    await loadCards();
  }

  void toggleReveal8Seconds(String id) {
    _revealTimers[id]?.cancel();
    if (_revealedIds.contains(id)) {
      _revealedIds.remove(id);
      notifyListeners();
      return;
    }
    _revealedIds.add(id);
    notifyListeners();
    _revealTimers[id] = Timer(const Duration(seconds: 8), () {
      _revealedIds.remove(id);
      notifyListeners();
    });
  }

  Future<void> copySensitive(String value) async {
    await _clipboardService.copyWithAutoClear(value);
  }

  @override
  void dispose() {
    for (final timer in _revealTimers.values) {
      timer.cancel();
    }
    super.dispose();
  }
}

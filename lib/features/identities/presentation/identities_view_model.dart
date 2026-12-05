import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/security/clipboard_security_service.dart';
import '../data/identities_repository.dart';
import '../domain/identity_document.dart';

class IdentitiesViewModel extends ChangeNotifier {
  final IdentitiesRepository _repository;
  final ClipboardSecurityService _clipboardService;

  List<IdentityDocument> _items = [];
  final Map<String, Timer> _revealTimers = {};
  final Set<String> _revealedIds = {};

  IdentitiesViewModel({
    required IdentitiesRepository repository,
    required ClipboardSecurityService clipboardService,
  })  : _repository = repository,
        _clipboardService = clipboardService;

  List<IdentityDocument> get items => _items;
  bool isRevealed(String id) => _revealedIds.contains(id);

  Future<void> loadIdentities() async {
    _items = await _repository.getAll();
    notifyListeners();
  }

  Future<void> addIdentity({
    required String fullName,
    required String documentNumber,
    required String documentType,
    required String countryName,
    String? expiryDate,
  }) async {
    await _repository.addIdentity(
      fullName: fullName,
      documentNumber: documentNumber,
      documentType: documentType,
      countryName: countryName,
      expiryDate: expiryDate,
    );
    await loadIdentities();
  }

  Future<void> deleteIdentity(String id) async {
    _revealTimers[id]?.cancel();
    _revealedIds.remove(id);
    await _repository.deleteIdentity(id);
    await loadIdentities();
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

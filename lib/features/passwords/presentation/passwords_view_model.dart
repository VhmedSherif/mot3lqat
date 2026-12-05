import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../core/security/clipboard_security_service.dart';
import '../../../core/security/password_strength_analyzer.dart';
import '../data/passwords_repository.dart';
import '../domain/password_entry.dart';

class PasswordsViewModel extends ChangeNotifier {
  final PasswordsRepository _repository;
  final ClipboardSecurityService _clipboardService;

  PasswordsViewModel({
    required PasswordsRepository repository,
    required ClipboardSecurityService clipboardService,
  })  : _repository = repository,
        _clipboardService = clipboardService;

  List<PasswordEntry> _entries = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String? _selectedCategory;
  bool _favoritesOnly = false;
  final Set<String> _revealedIds = {};
  final Map<String, Timer> _revealTimers = {};

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String? get selectedCategory => _selectedCategory;
  bool get favoritesOnly => _favoritesOnly;

  int get totalCount => _entries.length;

  int get weakCount => _entries
      .where(
        (e) =>
            PasswordStrengthAnalyzer.analyze(e.password).strength ==
            PasswordStrength.weak,
      )
      .length;

  int get reusedCount {
    final counts = <String, int>{};
    for (final entry in _entries) {
      if (entry.password.isEmpty) continue;
      counts[entry.password] = (counts[entry.password] ?? 0) + 1;
    }
    return _entries
        .where((e) => (counts[e.password] ?? 0) > 1)
        .length;
  }

  List<PasswordEntry> get entries {
    final query = _searchQuery.trim().toLowerCase();
    return _entries.where((entry) {
      if (_favoritesOnly && !entry.isFavorite) return false;
      if (_selectedCategory != null && entry.category != _selectedCategory) {
        return false;
      }
      if (query.isEmpty) return true;
      return entry.title.toLowerCase().contains(query) ||
          entry.username.toLowerCase().contains(query) ||
          entry.websiteUrl.toLowerCase().contains(query) ||
          entry.notes.toLowerCase().contains(query);
    }).toList();
  }

  bool isRevealed(String id) => _revealedIds.contains(id);

  Future<void> loadPasswords() async {
    _isLoading = true;
    notifyListeners();
    try {
      _entries = await _repository.getAll();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  void setCategory(String? category) {
    if (_selectedCategory == category) return;
    _selectedCategory = category;
    notifyListeners();
  }

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void toggleReveal(String id) {
    _revealTimers[id]?.cancel();
    if (_revealedIds.contains(id)) {
      _revealedIds.remove(id);
      _revealTimers.remove(id);
      notifyListeners();
      return;
    }

    _revealedIds.add(id);
    _revealTimers[id] = Timer(const Duration(seconds: 8), () {
      _revealedIds.remove(id);
      _revealTimers.remove(id);
      notifyListeners();
    });
    notifyListeners();
  }

  Future<void> copyValue(String value) async {
    await _clipboardService.copyWithAutoClear(value);
  }

  Future<void> savePassword(PasswordEntry entry) async {
    await _repository.save(entry);
    await loadPasswords();
  }

  Future<void> toggleFavorite(PasswordEntry entry) async {
    final updated = entry.copyWith(
      isFavorite: !entry.isFavorite,
      updatedAt: DateTime.now(),
    );
    await _repository.save(updated);
    await loadPasswords();
  }

  Future<void> deletePassword(String id) async {
    _revealTimers[id]?.cancel();
    _revealTimers.remove(id);
    _revealedIds.remove(id);
    await _repository.delete(id);
    await loadPasswords();
  }

  Future<void> clearAll() async {
    for (final timer in _revealTimers.values) {
      timer.cancel();
    }
    _revealTimers.clear();
    _revealedIds.clear();
    await _repository.clearAll();
    _entries = [];
    notifyListeners();
  }

  @override
  void dispose() {
    for (final timer in _revealTimers.values) {
      timer.cancel();
    }
    _revealTimers.clear();
    super.dispose();
  }
}

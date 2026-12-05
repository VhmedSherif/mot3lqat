import os

def write_file(path, content):
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content.lstrip("\n"))

# Feature: settings
write_file("lib/features/settings/presentation/settings_view_model.dart", r"""
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsViewModel extends ChangeNotifier {
  static const String _localeKey = 'mot3lqat_locale';
  static const String _themeKey = 'mot3lqat_theme_mode';
  static const String _bioKey = 'mot3lqat_biometric_enabled';

  Locale _locale = const Locale('en');
  ThemeMode _themeMode = ThemeMode.dark;
  bool _biometricEnabled = true;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get biometricEnabled => _biometricEnabled;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final lang = prefs.getString(_localeKey) ?? 'en';
    _locale = Locale(lang);
    final themeStr = prefs.getString(_themeKey) ?? 'dark';
    _themeMode = ThemeMode.values.firstWhere(
      (e) => e.name == themeStr,
      orElse: () => ThemeMode.dark,
    );
    _biometricEnabled = prefs.getBool(_bioKey) ?? true;
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode.name);
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    _biometricEnabled = enabled;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_bioKey, enabled);
  }
}
""")

write_file("lib/features/settings/presentation/settings_screen.dart", r"""
import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/security/pin_security_service.dart';
import 'settings_view_model.dart';

class SettingsScreen extends StatelessWidget {
  final SettingsViewModel settingsVm;
  final PinSecurityService pinService;
  final VoidCallback onLockVault;

  const SettingsScreen({
    super.key,
    required this.settingsVm,
    required this.pinService,
    required this.onLockVault,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.verified_user, color: Color(0xFF5B9AA0)),
            title: Text(loc.t('securityStatus')),
            subtitle: const Text('HiveAesCipher + FlutterSecureStorage + FLAG_SECURE'),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.language),
                title: Text(loc.t('language')),
                trailing: SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('EN')),
                    ButtonSegment(value: 'ar', label: Text('AR')),
                  ],
                  selected: {settingsVm.locale.languageCode},
                  onSelectionChanged: (sel) => settingsVm.setLocale(Locale(sel.first)),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(Icons.palette_outlined),
                title: Text(loc.t('theme')),
                trailing: DropdownButton<ThemeMode>(
                  value: settingsVm.themeMode,
                  underline: const SizedBox.shrink(),
                  items: [
                    DropdownMenuItem(value: ThemeMode.dark, child: Text(loc.t('darkMode'))),
                    DropdownMenuItem(value: ThemeMode.light, child: Text(loc.t('lightMode'))),
                    DropdownMenuItem(value: ThemeMode.system, child: Text(loc.t('systemMode'))),
                  ],
                  onChanged: (mode) {
                    if (mode != null) settingsVm.setThemeMode(mode);
                  },
                ),
              ),
              const Divider(height: 1),
              SwitchListTile(
                secondary: const Icon(Icons.fingerprint),
                title: Text(loc.t('biometricUnlock')),
                value: settingsVm.biometricEnabled,
                onChanged: settingsVm.setBiometricEnabled,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => _showChangePinDialog(context, loc),
          icon: const Icon(Icons.pin_outlined),
          label: Text(loc.t('changePin')),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: onLockVault,
          icon: const Icon(Icons.lock_outline),
          label: Text(loc.t('lockNow')),
        ),
      ],
    );
  }

  Future<void> _showChangePinDialog(BuildContext context, AppLocalizations loc) async {
    final pinCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? error;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(loc.t('changePin')),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: pinCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: loc.t('createPin')),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: confirmCtrl,
                obscureText: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(labelText: loc.t('confirmPin')),
              ),
              if (error != null) ...[
                const SizedBox(height: 8),
                Text(error!, style: TextStyle(color: Theme.of(ctx).colorScheme.error)),
              ],
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: Text(loc.t('cancel'))),
            FilledButton(
              onPressed: () async {
                if (pinCtrl.text.length < 4) {
                  setState(() => error = loc.t('pinMinLength'));
                  return;
                }
                if (pinCtrl.text != confirmCtrl.text) {
                  setState(() => error = loc.t('pinMismatch'));
                  return;
                }
                await pinService.setPin(pinCtrl.text);
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: Text(loc.t('save')),
            ),
          ],
        ),
      ),
    );
  }
}
""")

# Feature: vault_lock
write_file("lib/features/vault_lock/presentation/vault_lock_view_model.dart", r"""
import 'package:flutter/material.dart';
import '../../../core/security/biometric_service.dart';
import '../../../core/security/pin_security_service.dart';

class VaultLockViewModel extends ChangeNotifier {
  final PinSecurityService _pinService;
  final BiometricService _biometricService;

  bool _isLocked = true;
  bool _hasPin = false;
  bool _showPrivacyShield = false;
  String? _errorMessage;

  VaultLockViewModel({
    required PinSecurityService pinService,
    required BiometricService biometricService,
  })  : _pinService = pinService,
        _biometricService = biometricService;

  bool get isLocked => _isLocked;
  bool get hasPin => _hasPin;
  bool get showPrivacyShield => _showPrivacyShield;
  String? get errorMessage => _errorMessage;

  Future<void> initialize() async {
    _hasPin = await _pinService.hasPin();
    notifyListeners();
  }

  void setPrivacyShield(bool visible) {
    if (_showPrivacyShield == visible) return;
    _showPrivacyShield = visible;
    notifyListeners();
  }

  void lock() {
    _isLocked = true;
    _errorMessage = null;
    notifyListeners();
  }

  Future<bool> createPin(String pin, String confirmPin, String mismatchMsg, String minLenMsg) async {
    if (pin.length < 4) {
      _errorMessage = minLenMsg;
      notifyListeners();
      return false;
    }
    if (pin != confirmPin) {
      _errorMessage = mismatchMsg;
      notifyListeners();
      return false;
    }
    await _pinService.setPin(pin);
    _hasPin = true;
    _isLocked = false;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  Future<bool> unlockWithPin(String pin, String invalidMsg) async {
    final ok = await _pinService.verifyPin(pin);
    if (ok) {
      _isLocked = false;
      _errorMessage = null;
    } else {
      _errorMessage = invalidMsg;
    }
    notifyListeners();
    return ok;
  }

  Future<bool> unlockWithBiometrics(String reason) async {
    final ok = await _biometricService.authenticate(reason: reason);
    if (ok) {
      _isLocked = false;
      _errorMessage = null;
      notifyListeners();
    }
    return ok;
  }
}
""")

write_file("lib/features/vault_lock/presentation/vault_lock_screen.dart", r"""
import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import 'vault_lock_view_model.dart';

class VaultLockScreen extends StatefulWidget {
  final VaultLockViewModel viewModel;
  final bool biometricEnabled;

  const VaultLockScreen({
    super.key,
    required this.viewModel,
    required this.biometricEnabled,
  });

  @override
  State<VaultLockScreen> createState() => _VaultLockScreenState();
}

class _VaultLockScreenState extends State<VaultLockScreen> {
  final _pinCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.viewModel.hasPin && widget.biometricEnabled) {
        final loc = AppLocalizations.of(context);
        widget.viewModel.unlockWithBiometrics(loc.t('unlockWithBiometrics'));
      }
    });
  }

  @override
  void dispose() {
    _pinCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final hasPin = widget.viewModel.hasPin;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 400),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Image.asset('assets/icon.png', height: 84, errorBuilder: (_, __, ___) {
                    return const Icon(Icons.shield_outlined, size: 72, color: Color(0xFFE68A1E));
                  }),
                  const SizedBox(height: 16),
                  Text(
                    loc.t('vaultLocked'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  TextField(
                    controller: _pinCtrl,
                    obscureText: true,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: hasPin ? loc.t('enterPin') : loc.t('createPin'),
                      prefixIcon: const Icon(Icons.lock_outline),
                    ),
                  ),
                  if (!hasPin) ...[
                    const SizedBox(height: 12),
                    TextField(
                      controller: _confirmCtrl,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: loc.t('confirmPin'),
                        prefixIcon: const Icon(Icons.lock_reset),
                      ),
                    ),
                  ],
                  if (widget.viewModel.errorMessage != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      widget.viewModel.errorMessage!,
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        if (hasPin) {
                          widget.viewModel.unlockWithPin(_pinCtrl.text, loc.t('invalidPin'));
                        } else {
                          widget.viewModel.createPin(
                            _pinCtrl.text,
                            _confirmCtrl.text,
                            loc.t('pinMismatch'),
                            loc.t('pinMinLength'),
                          );
                        }
                      },
                      child: Text(hasPin ? loc.t('unlock') : loc.t('setPin')),
                    ),
                  ),
                  if (hasPin && widget.biometricEnabled) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => widget.viewModel.unlockWithBiometrics(
                          loc.t('unlockWithBiometrics'),
                        ),
                        icon: const Icon(Icons.fingerprint),
                        label: Text(loc.t('unlockWithBiometrics')),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
""")

# Feature: cards (Domain, Data, Presentation)
write_file("lib/features/cards/domain/payment_card.dart", r"""
class PaymentCard {
  final String id;
  final String holderName;
  final String cardNumber;
  final String expiryDate;
  final String? cvv;
  final String bankName;
  final DateTime createdAt;

  const PaymentCard({
    required this.id,
    required this.holderName,
    required this.cardNumber,
    required this.expiryDate,
    this.cvv,
    required this.bankName,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'holderName': holderName,
        'cardNumber': cardNumber,
        'expiryDate': expiryDate,
        'cvv': cvv,
        'bankName': bankName,
        'createdAt': createdAt.toIso8601String(),
      };

  factory PaymentCard.fromMap(Map<dynamic, dynamic> map) => PaymentCard(
        id: map['id'] as String,
        holderName: map['holderName'] as String? ?? '',
        cardNumber: map['cardNumber'] as String? ?? '',
        expiryDate: map['expiryDate'] as String? ?? '',
        cvv: map['cvv'] as String?,
        bankName: map['bankName'] as String? ?? '',
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}
""")

write_file("lib/features/cards/data/cards_repository.dart", r"""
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
""")

write_file("lib/features/cards/data/ocr_scanner_service.dart", r"""
import 'dart:io';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class OcrScannerService {
  final ImagePicker _picker = ImagePicker();

  Future<String?> scanTextFromCamera() async {
    final picked = await _picker.pickImage(source: ImageSource.camera);
    if (picked == null) return null;

    final file = File(picked.path);
    try {
      final inputImage = InputImage.fromFilePath(file.path);
      final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      try {
        final recognized = await recognizer.processImage(inputImage);
        return recognized.text;
      } finally {
        await recognizer.close();
      }
    } finally {
      if (await file.exists()) {
        await file.delete();
      }
    }
  }
}
""")

write_file("lib/features/cards/presentation/cards_view_model.dart", r"""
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
""")

write_file("lib/features/cards/presentation/cards_screen.dart", r"""
import 'package:flip_card/flip_card.dart';
import 'package:flutter/material.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/security/masking_utils.dart';
import '../../../core/validators/bin_detector.dart';
import '../../../core/validators/expiry_radar.dart';
import '../../../core/validators/luhn_validator.dart';
import '../data/ocr_scanner_service.dart';
import '../domain/payment_card.dart';
import 'cards_view_model.dart';

class CardsScreen extends StatelessWidget {
  final CardsViewModel viewModel;
  final OcrScannerService ocrService;

  const CardsScreen({
    super.key,
    required this.viewModel,
    required this.ocrService,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final cards = viewModel.cards;

    return Scaffold(
      body: cards.isEmpty
          ? Center(child: Text(loc.t('noCards')))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: cards.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (ctx, i) => _buildCardTile(ctx, loc, cards[i]),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddCardSheet(context, loc),
        icon: const Icon(Icons.add_card),
        label: Text(loc.t('addCard')),
      ),
    );
  }

  Widget _buildCardTile(BuildContext context, AppLocalizations loc, PaymentCard card) {
    final revealed = viewModel.isRevealed(card.id);
    final network = BinDetector.detectNetwork(card.cardNumber);
    final networkName = BinDetector.networkLabel(network, arabic: loc.isArabic);
    final expiryStatus = ExpiryRadar.evaluateMonthYear(card.expiryDate);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FlipCard(
          direction: FlipDirection.HORIZONTAL,
          front: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              gradient: const LinearGradient(
                colors: [Color(0xFF1C242B), Color(0xFF2B3B47)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      card.bankName.isEmpty ? networkName : '${card.bankName} • $networkName',
                      style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w600),
                    ),
                    _expiryBadge(loc, expiryStatus),
                  ],
                ),
                const SizedBox(height: 22),
                Text(
                  revealed
                      ? MaskingUtils.formatCardNumber(card.cardNumber)
                      : MaskingUtils.maskCardNumber(card.cardNumber),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(card.holderName, style: const TextStyle(color: Colors.white)),
                    Text(card.expiryDate, style: const TextStyle(color: Color(0xFFE68A1E))),
                  ],
                ),
              ],
            ),
          ),
          back: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: const Color(0xFF242E37),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(height: 36, color: Colors.black54),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'CVV: ${revealed ? (card.cvv ?? "---") : "•••"}',
                      style: const TextStyle(color: Colors.white, fontSize: 16),
                    ),
                    Text(loc.t('tapToFlip'), style: const TextStyle(color: Colors.white54, fontSize: 12)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            TextButton.icon(
              onPressed: () => viewModel.toggleReveal8Seconds(card.id),
              icon: Icon(revealed ? Icons.visibility_off : Icons.visibility),
              label: Text(revealed ? loc.t('hide') : loc.t('reveal8s')),
            ),
            TextButton.icon(
              onPressed: () async {
                await viewModel.copySensitive(card.cardNumber);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(loc.t('copiedAutoClear'))),
                  );
                }
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copy'),
            ),
            IconButton(
              onPressed: () => viewModel.deleteCard(card.id),
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            ),
          ],
        ),
      ],
    );
  }

  Widget _expiryBadge(AppLocalizations loc, ExpiryStatus status) {
    Color color = const Color(0xFF5B9AA0);
    String label = loc.t('valid');
    if (status == ExpiryStatus.expiringSoon) {
      color = const Color(0xFFE68A1E);
      label = loc.t('expiringSoon');
    } else if (status == ExpiryStatus.expired) {
      color = Colors.redAccent;
      label = loc.t('expired');
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(color: color.withAlpha(50), borderRadius: BorderRadius.circular(8)),
      child: Text(label, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Future<void> _showAddCardSheet(BuildContext context, AppLocalizations loc) async {
    final holderCtrl = TextEditingController();
    final numberCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    final cvvCtrl = TextEditingController();
    final bankCtrl = TextEditingController();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final network = BinDetector.detectNetwork(numberCtrl.text);
          final luhnOk = numberCtrl.text.replaceAll(RegExp(r'\D'), '').length >= 12
              ? LuhnValidator.isValid(numberCtrl.text)
              : null;

          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(loc.t('addCard'), style: Theme.of(ctx).textTheme.titleLarge),
                      TextButton.icon(
                        onPressed: () async {
                          final raw = await ocrService.scanTextFromCamera();
                          if (raw == null) return;
                          final cardMatch = RegExp(r'(?:\d[ -]*?){13,19}').firstMatch(raw);
                          final expMatch = RegExp(r'\b(0[1-9]|1[0-2])/\d{2}\b').firstMatch(raw);
                          if (cardMatch != null) {
                            numberCtrl.text = cardMatch.group(0)!.replaceAll(RegExp(r'\D'), '');
                          }
                          if (expMatch != null) {
                            expiryCtrl.text = expMatch.group(0)!;
                          }
                          setState(() {});
                        },
                        icon: const Icon(Icons.document_scanner_outlined),
                        label: Text(loc.t('scanWithOcr')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: bankCtrl,
                    decoration: InputDecoration(labelText: loc.t('bankName')),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: holderCtrl,
                    decoration: InputDecoration(labelText: loc.t('cardHolder')),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: numberCtrl,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: loc.t('cardNumber'),
                      helperText: '${BinDetector.networkLabel(network, arabic: loc.isArabic)}'
                          '${luhnOk == null ? "" : (luhnOk ? " • ${loc.t('luhnValid')}" : " • ${loc.t('luhnInvalid')}")}',
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: expiryCtrl,
                          decoration: InputDecoration(labelText: loc.t('expiryDate')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: cvvCtrl,
                          obscureText: true,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(labelText: loc.t('cvvOptional')),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        if (numberCtrl.text.trim().isEmpty) return;
                        await viewModel.addCard(
                          holderName: holderCtrl.text.trim(),
                          cardNumber: numberCtrl.text.trim(),
                          expiryDate: expiryCtrl.text.trim(),
                          cvv: cvvCtrl.text.trim(),
                          bankName: bankCtrl.text.trim(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Text(loc.t('save')),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
""")

# Feature: identities
write_file("lib/features/identities/domain/identity_document.dart", r"""
class IdentityDocument {
  final String id;
  final String fullName;
  final String documentNumber;
  final String documentType;
  final String countryName;
  final String? expiryDate;
  final DateTime createdAt;

  const IdentityDocument({
    required this.id,
    required this.fullName,
    required this.documentNumber,
    required this.documentType,
    required this.countryName,
    this.expiryDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'fullName': fullName,
        'documentNumber': documentNumber,
        'documentType': documentType,
        'countryName': countryName,
        'expiryDate': expiryDate,
        'createdAt': createdAt.toIso8601String(),
      };

  factory IdentityDocument.fromMap(Map<dynamic, dynamic> map) => IdentityDocument(
        id: map['id'] as String,
        fullName: map['fullName'] as String? ?? '',
        documentNumber: map['documentNumber'] as String? ?? '',
        documentType: map['documentType'] as String? ?? 'National ID',
        countryName: map['countryName'] as String? ?? 'Egypt',
        expiryDate: map['expiryDate'] as String?,
        createdAt: DateTime.tryParse(map['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}
""")

write_file("lib/features/identities/data/identities_repository.dart", r"""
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
""")

write_file("lib/features/identities/presentation/identities_view_model.dart", r"""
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
""")

write_file("lib/features/identities/presentation/identities_screen.dart", r"""
import 'package:country_picker/country_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../core/security/masking_utils.dart';
import '../../../core/validators/egyptian_id_parser.dart';
import '../../../core/validators/expiry_radar.dart';
import '../../cards/data/ocr_scanner_service.dart';
import '../domain/identity_document.dart';
import 'identities_view_model.dart';

class IdentitiesScreen extends StatelessWidget {
  final IdentitiesViewModel viewModel;
  final OcrScannerService ocrService;

  const IdentitiesScreen({
    super.key,
    required this.viewModel,
    required this.ocrService,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context);
    final items = viewModel.items;

    return Scaffold(
      body: items.isEmpty
          ? Center(child: Text(loc.t('noIds')))
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (ctx, i) => _buildIdentityCard(ctx, loc, items[i]),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddIdentitySheet(context, loc),
        icon: const Icon(Icons.badge_outlined),
        label: Text(loc.t('addId')),
      ),
    );
  }

  Widget _buildIdentityCard(BuildContext context, AppLocalizations loc, IdentityDocument doc) {
    final revealed = viewModel.isRevealed(doc.id);
    final egyptInfo = EgyptianIdParser.parse(doc.documentNumber);
    final expiryStatus = doc.expiryDate != null && doc.expiryDate!.isNotEmpty
        ? ExpiryRadar.evaluateMonthYear(doc.expiryDate!)
        : ExpiryStatus.valid;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('${doc.documentType} • ${doc.countryName}',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                if (doc.expiryDate != null && doc.expiryDate!.isNotEmpty)
                  Text(
                    expiryStatus == ExpiryStatus.expired
                        ? loc.t('expired')
                        : (expiryStatus == ExpiryStatus.expiringSoon
                            ? loc.t('expiringSoon')
                            : doc.expiryDate!),
                    style: TextStyle(
                      color: expiryStatus == ExpiryStatus.expired
                          ? Colors.redAccent
                          : const Color(0xFFE68A1E),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(doc.fullName, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              revealed ? doc.documentNumber : MaskingUtils.maskIdNumber(doc.documentNumber),
              style: const TextStyle(fontSize: 18, letterSpacing: 1.2, fontWeight: FontWeight.bold),
            ),
            if (egyptInfo != null) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  Chip(
                    label: Text(
                      '${loc.t('birthDate')}: ${DateFormat('yyyy-MM-dd').format(egyptInfo.birthDate)}',
                    ),
                  ),
                  Chip(
                    label: Text(
                      '${loc.t('governorate')}: ${loc.isArabic ? egyptInfo.governorateAr : egyptInfo.governorateEn}',
                    ),
                  ),
                  Chip(
                    label: Text(
                      '${loc.t('gender')}: ${egyptInfo.genderLabel(arabic: loc.isArabic)}',
                    ),
                  ),
                ],
              ),
            ],
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => viewModel.toggleReveal8Seconds(doc.id),
                  icon: Icon(revealed ? Icons.visibility_off : Icons.visibility),
                  label: Text(revealed ? loc.t('hide') : loc.t('reveal8s')),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await viewModel.copySensitive(doc.documentNumber);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(loc.t('copiedAutoClear'))),
                      );
                    }
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('Copy'),
                ),
                IconButton(
                  onPressed: () => viewModel.deleteIdentity(doc.id),
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showAddIdentitySheet(BuildContext context, AppLocalizations loc) async {
    final nameCtrl = TextEditingController();
    final numCtrl = TextEditingController();
    final expiryCtrl = TextEditingController();
    String selectedType = loc.t('nationalId');
    String selectedCountry = 'Egypt';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) {
          final parsed = EgyptianIdParser.parse(numCtrl.text);
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 16,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(loc.t('addId'), style: Theme.of(ctx).textTheme.titleLarge),
                      TextButton.icon(
                        onPressed: () async {
                          final raw = await ocrService.scanTextFromCamera();
                          if (raw == null) return;
                          final idMatch = RegExp(r'\b\d{14}\b').firstMatch(raw);
                          if (idMatch != null) {
                            numCtrl.text = idMatch.group(0)!;
                            setState(() {});
                          }
                        },
                        icon: const Icon(Icons.document_scanner_outlined),
                        label: Text(loc.t('scanWithOcr')),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    value: selectedType,
                    decoration: InputDecoration(labelText: loc.t('documentType')),
                    items: [
                      DropdownMenuItem(value: loc.t('nationalId'), child: Text(loc.t('nationalId'))),
                      DropdownMenuItem(value: loc.t('passport'), child: Text(loc.t('passport'))),
                      DropdownMenuItem(value: loc.t('driverLicense'), child: Text(loc.t('driverLicense'))),
                    ],
                    onChanged: (v) {
                      if (v != null) setState(() => selectedType = v);
                    },
                  ),
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text('${loc.t('country')}: $selectedCountry'),
                    trailing: TextButton(
                      onPressed: () => showCountryPicker(
                        context: ctx,
                        onSelect: (Country c) => setState(() => selectedCountry = c.name),
                      ),
                      child: Text(loc.t('selectCountry')),
                    ),
                  ),
                  TextField(
                    controller: nameCtrl,
                    decoration: InputDecoration(labelText: loc.t('fullName')),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: numCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: loc.t('idNumber'),
                      helperText: parsed == null
                          ? null
                          : '${loc.isArabic ? parsed.governorateAr : parsed.governorateEn} • '
                              '${DateFormat('yyyy-MM-dd').format(parsed.birthDate)} • '
                              '${parsed.genderLabel(arabic: loc.isArabic)}',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: expiryCtrl,
                    decoration: InputDecoration(labelText: loc.t('expiryDate')),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () async {
                        if (numCtrl.text.trim().isEmpty) return;
                        await viewModel.addIdentity(
                          fullName: nameCtrl.text.trim(),
                          documentNumber: numCtrl.text.trim(),
                          documentType: selectedType,
                          countryName: selectedCountry,
                          expiryDate: expiryCtrl.text.trim(),
                        );
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      child: Text(loc.t('save')),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
""")

# main.dart
write_file("lib/main.dart", r"""
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'core/localization/app_localizations.dart';
import 'core/security/biometric_service.dart';
import 'core/security/clipboard_security_service.dart';
import 'core/security/encryption_service.dart';
import 'core/security/pin_security_service.dart';
import 'core/security/vault_lifecycle_guard.dart';
import 'core/theme/app_theme.dart';
import 'features/cards/data/cards_repository.dart';
import 'features/cards/data/ocr_scanner_service.dart';
import 'features/cards/presentation/cards_screen.dart';
import 'features/cards/presentation/cards_view_model.dart';
import 'features/identities/data/identities_repository.dart';
import 'features/identities/presentation/identities_screen.dart';
import 'features/identities/presentation/identities_view_model.dart';
import 'features/settings/presentation/settings_screen.dart';
import 'features/settings/presentation/settings_view_model.dart';
import 'features/vault_lock/presentation/vault_lock_screen.dart';
import 'features/vault_lock/presentation/vault_lock_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  final encryptionService = EncryptionService();
  final pinService = PinSecurityService();
  final biometricService = BiometricService();
  final clipboardService = ClipboardSecurityService();

  final settingsVm = SettingsViewModel();
  await settingsVm.load();

  final lockVm = VaultLockViewModel(
    pinService: pinService,
    biometricService: biometricService,
  );
  await lockVm.initialize();

  final cardsVm = CardsViewModel(
    repository: CardsRepository(encryptionService: encryptionService),
    clipboardService: clipboardService,
  );

  final identitiesVm = IdentitiesViewModel(
    repository: IdentitiesRepository(encryptionService: encryptionService),
    clipboardService: clipboardService,
  );

  runApp(Mot3lqatApp(
    settingsVm: settingsVm,
    lockVm: lockVm,
    cardsVm: cardsVm,
    identitiesVm: identitiesVm,
    pinService: pinService,
  ));
}

class Mot3lqatApp extends StatefulWidget {
  final SettingsViewModel settingsVm;
  final VaultLockViewModel lockVm;
  final CardsViewModel cardsVm;
  final IdentitiesViewModel identitiesVm;
  final PinSecurityService pinService;

  const Mot3lqatApp({
    super.key,
    required this.settingsVm,
    required this.lockVm,
    required this.cardsVm,
    required this.identitiesVm,
    required this.pinService,
  });

  @override
  State<Mot3lqatApp> createState() => _Mot3lqatAppState();
}

class _Mot3lqatAppState extends State<Mot3lqatApp> {
  late final VaultLifecycleGuard _lifecycleGuard;
  final OcrScannerService _ocrService = OcrScannerService();
  int _tabIndex = 0;

  @override
  void initState() {
    super.initState();
    _lifecycleGuard = VaultLifecycleGuard(
      onBackgrounded: widget.lockVm.lock,
      onPrivacyShieldChanged: widget.lockVm.setPrivacyShield,
    );
    widget.lockVm.addListener(_onLockChanged);
  }

  void _onLockChanged() {
    if (!widget.lockVm.isLocked) {
      widget.cardsVm.loadCards();
      widget.identitiesVm.loadIdentities();
    }
  }

  @override
  void dispose() {
    widget.lockVm.removeListener(_onLockChanged);
    _lifecycleGuard.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        widget.settingsVm,
        widget.lockVm,
        widget.cardsVm,
        widget.identitiesVm,
      ]),
      builder: (context, _) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Mot3lqat',
          locale: widget.settingsVm.locale,
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: widget.settingsVm.themeMode,
          home: Stack(
            children: [
              if (widget.lockVm.isLocked)
                VaultLockScreen(
                  viewModel: widget.lockVm,
                  biometricEnabled: widget.settingsVm.biometricEnabled,
                )
              else
                Builder(
                  builder: (ctx) {
                    final loc = AppLocalizations.of(ctx);
                    return Scaffold(
                      appBar: AppBar(title: Text(loc.t('appTitle'))),
                      body: IndexedStack(
                        index: _tabIndex,
                        children: [
                          CardsScreen(viewModel: widget.cardsVm, ocrService: _ocrService),
                          IdentitiesScreen(viewModel: widget.identitiesVm, ocrService: _ocrService),
                          SettingsScreen(
                            settingsVm: widget.settingsVm,
                            pinService: widget.pinService,
                            onLockVault: widget.lockVm.lock,
                          ),
                        ],
                      ),
                      bottomNavigationBar: NavigationBar(
                        selectedIndex: _tabIndex,
                        onDestinationSelected: (i) => setState(() => _tabIndex = i),
                        destinations: [
                          NavigationDestination(
                            icon: const Icon(Icons.credit_card_outlined),
                            selectedIcon: const Icon(Icons.credit_card),
                            label: loc.t('cardsTab'),
                          ),
                          NavigationDestination(
                            icon: const Icon(Icons.badge_outlined),
                            selectedIcon: const Icon(Icons.badge),
                            label: loc.t('idsTab'),
                          ),
                          NavigationDestination(
                            icon: const Icon(Icons.settings_outlined),
                            selectedIcon: const Icon(Icons.settings),
                            label: loc.t('settingsTab'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              if (widget.lockVm.showPrivacyShield)
                Container(
                  color: const Color(0xFF1C242B),
                  alignment: Alignment.center,
                  child: const Icon(Icons.shield, size: 72, color: Color(0xFFE68A1E)),
                ),
            ],
          ),
        );
      },
    );
  }
}
""")

# Comprehensive Tests in test/
write_file("test/egyptian_id_parser_test.dart", r"""
import 'package:flutter_test/flutter_test.dart';
import 'package:mot3lqat/core/validators/egyptian_id_parser.dart';

void main() {
  group('EgyptianIdParser', () {
    test('parses valid 14-digit 1990s Cairo male national ID', () {
      final info = EgyptianIdParser.parse('29505150101234');
      expect(info, isNotNull);
      expect(info!.birthDate, DateTime(1995, 5, 15));
      expect(info.governorateEn, 'Cairo');
      expect(info.governorateAr, 'القاهرة');
      expect(info.isMale, isTrue);
    });

    test('parses valid 2000s Alexandria female national ID', () {
      final info = EgyptianIdParser.parse('30211200201245');
      expect(info, isNotNull);
      expect(info!.birthDate, DateTime(2002, 11, 20));
      expect(info.governorateEn, 'Alexandria');
      expect(info.isMale, isFalse);
    });

    test('returns null for invalid length or century', () {
      expect(EgyptianIdParser.parse('12345'), isNull);
      expect(EgyptianIdParser.parse('19505150101234'), isNull);
    });
  });
}
""")

write_file("test/bin_and_luhn_test.dart", r"""
import 'package:flutter_test/flutter_test.dart';
import 'package:mot3lqat/core/validators/bin_detector.dart';
import 'package:mot3lqat/core/validators/luhn_validator.dart';

void main() {
  group('BinDetector & LuhnValidator', () {
    test('detects Meeza BIN range 507803-507810', () {
      expect(BinDetector.detectNetwork('5078031234567890'), CardNetwork.meeza);
      expect(BinDetector.detectNetwork('5078109999999999'), CardNetwork.meeza);
    });

    test('detects Visa, Mastercard, and Amex', () {
      expect(BinDetector.detectNetwork('4111111111111111'), CardNetwork.visa);
      expect(BinDetector.detectNetwork('5500000000000004'), CardNetwork.mastercard);
      expect(BinDetector.detectNetwork('378282246310005'), CardNetwork.amex);
    });

    test('validates Luhn checksums accurately', () {
      expect(LuhnValidator.isValid('4111111111111111'), isTrue);
      expect(LuhnValidator.isValid('4111111111111112'), isFalse);
    });
  });
}
""")

write_file("test/security_and_radar_test.dart", r"""
import 'package:flutter_test/flutter_test.dart';
import 'package:mot3lqat/core/security/masking_utils.dart';
import 'package:mot3lqat/core/security/pin_security_service.dart';
import 'package:mot3lqat/core/validators/expiry_radar.dart';

void main() {
  group('Security & ExpiryRadar', () {
    test('hashes and verifies PIN with random salt', () {
      final salt = PinSecurityService.generateSalt();
      final stored = PinSecurityService.hashPin('246810', salt);
      expect(PinSecurityService.verifyPinHash('246810', stored), isTrue);
      expect(PinSecurityService.verifyPinHash('000000', stored), isFalse);
    });

    test('masks card and ID numbers properly', () {
      expect(MaskingUtils.maskCardNumber('4111111111111234'), '•••• •••• •••• 1234');
      expect(MaskingUtils.maskIdNumber('29505150101234'), '••••••••••1234');
    });

    test('evaluates expiry radar statuses', () {
      final now = DateTime(2026, 12, 5);
      expect(ExpiryRadar.evaluateMonthYear('10/26', now: now), ExpiryStatus.expired);
      expect(ExpiryRadar.evaluateMonthYear('01/27', now: now), ExpiryStatus.expiringSoon);
      expect(ExpiryRadar.evaluateMonthYear('12/28', now: now), ExpiryStatus.valid);
    });
  });
}
""")

print("Part 3 complete!")

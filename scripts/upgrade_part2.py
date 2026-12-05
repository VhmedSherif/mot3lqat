import os

def write_file(path, content):
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content.lstrip("\n"))

write_file("lib/core/theme/app_theme.dart", r"""
import 'package:flutter/material.dart';

class AppColors {
  static const Color primaryDark = Color(0xFF1C242B);
  static const Color accentAmber = Color(0xFFE68A1E);
  static const Color secondaryTeal = Color(0xFF5B9AA0);
  static const Color lightSurface = Color(0xFFF5F7F9);
  static const Color darkSurface = Color(0xFF242E37);
  static const Color darkCard = Color(0xFF2B3640);
}

class AppTheme {
  static ThemeData get lightTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.primaryDark,
      brightness: Brightness.light,
      primary: AppColors.primaryDark,
      secondary: AppColors.accentAmber,
      tertiary: AppColors.secondaryTeal,
      surface: AppColors.lightSurface,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.lightSurface,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accentAmber,
        foregroundColor: Colors.white,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
      ),
    );
  }

  static ThemeData get darkTheme {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: AppColors.secondaryTeal,
      brightness: Brightness.dark,
      primary: AppColors.accentAmber,
      secondary: AppColors.secondaryTeal,
      tertiary: AppColors.accentAmber,
      surface: AppColors.darkSurface,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.primaryDark,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.primaryDark,
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppColors.accentAmber,
        foregroundColor: AppColors.primaryDark,
      ),
      cardTheme: CardThemeData(
        color: AppColors.darkCard,
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: AppColors.darkSurface,
      ),
    );
  }
}
""")

write_file("lib/core/localization/app_localizations.dart", r"""
import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  const AppLocalizations(this.locale);

  bool get isArabic => locale.languageCode == 'ar';

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations) ??
        const AppLocalizations(Locale('en'));
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  static const Map<String, Map<String, String>> _strings = {
    'en': {
      'appTitle': 'Mot3lqat',
      'vaultLocked': 'Vault Locked',
      'unlockWithBiometrics': 'Unlock with Biometrics',
      'enterPin': 'Enter 6-Digit PIN',
      'createPin': 'Create 6-Digit Vault PIN',
      'confirmPin': 'Confirm PIN',
      'pinMismatch': 'PINs do not match',
      'invalidPin': 'Incorrect PIN',
      'pinMinLength': 'PIN must be at least 4 digits',
      'setPin': 'Set PIN',
      'unlock': 'Unlock',
      'cardsTab': 'Cards',
      'idsTab': 'Identities',
      'settingsTab': 'Settings',
      'addCard': 'Add Card',
      'addId': 'Add Identity',
      'cardHolder': 'Cardholder Name',
      'cardNumber': 'Card Number',
      'expiryDate': 'Expiry Date (MM/YY)',
      'cvvOptional': 'CVV (Optional)',
      'bankName': 'Bank / Label',
      'save': 'Save',
      'cancel': 'Cancel',
      'delete': 'Delete',
      'scanWithOcr': 'Scan via Camera (OCR)',
      'reveal8s': 'Reveal (8s)',
      'hide': 'Hide',
      'copiedAutoClear': 'Copied! Clipboard clears in 30s',
      'noCards': 'No payment cards stored yet.',
      'noIds': 'No identities stored yet.',
      'fullName': 'Full Name',
      'idNumber': 'National ID / Document Number',
      'documentType': 'Document Type',
      'nationalId': 'National ID',
      'passport': 'Passport',
      'driverLicense': 'Driver License',
      'country': 'Issuing Country',
      'selectCountry': 'Select Country',
      'birthDate': 'Birth Date',
      'governorate': 'Governorate',
      'gender': 'Gender',
      'expiryRadar': 'Expiry Radar',
      'expired': 'Expired',
      'expiringSoon': 'Expiring Soon',
      'valid': 'Valid',
      'luhnValid': 'Luhn Valid',
      'luhnInvalid': 'Invalid Card Checksum',
      'language': 'Language',
      'theme': 'Theme',
      'darkMode': 'Dark Mode',
      'lightMode': 'Light Mode',
      'systemMode': 'System Default',
      'biometricUnlock': 'Biometric Unlock',
      'changePin': 'Change Vault PIN',
      'lockNow': 'Lock Vault Now',
      'securityStatus': 'AES-256 Zero-Knowledge Active',
      'privacyShield': 'Mot3lqat Privacy Shield Active',
      'tapToFlip': 'Tap card to flip',
      'ocrNoText': 'Could not detect numbers from image.',
    },
    'ar': {
      'appTitle': 'متعلقات',
      'vaultLocked': 'الخزنة مقفلة',
      'unlockWithBiometrics': 'فتح بالبصمة',
      'enterPin': 'أدخل رمز PIN',
      'createPin': 'إنشاء رمز PIN للخزنة',
      'confirmPin': 'تأكيد رمز PIN',
      'pinMismatch': 'رمزا PIN غير متطابقين',
      'invalidPin': 'رمز PIN غير صحيح',
      'pinMinLength': 'يجب أن يكون الرمز 4 أرقام على الأقل',
      'setPin': 'حفظ الرمز',
      'unlock': 'فتح الخزنة',
      'cardsTab': 'البطاقات',
      'idsTab': 'الهويات',
      'settingsTab': 'الإعدادات',
      'addCard': 'إضافة بطاقة',
      'addId': 'إضافة هوية',
      'cardHolder': 'اسم حامل البطاقة',
      'cardNumber': 'رقم البطاقة',
      'expiryDate': 'تاريخ الانتهاء (MM/YY)',
      'cvvOptional': 'رمز CVV (اختياري)',
      'bankName': 'البنك / التسمية',
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'delete': 'حذف',
      'scanWithOcr': 'مسح بالكاميرا (OCR)',
      'reveal8s': 'إظهار (8 ث)',
      'hide': 'إخفاء',
      'copiedAutoClear': 'تم النسخ! سيتم مسح الحافظة خلال 30 ثانية',
      'noCards': 'لا توجد بطاقات محفوظة بعد.',
      'noIds': 'لا توجد هويات محفوظة بعد.',
      'fullName': 'الاسم الكامل',
      'idNumber': 'الرقم القومي / رقم الوثيقة',
      'documentType': 'نوع الوثيقة',
      'nationalId': 'بطاقة رقم قومي',
      'passport': 'جواز سفر',
      'driverLicense': 'رخصة قيادة',
      'country': 'الدولة المصدرة',
      'selectCountry': 'اختر الدولة',
      'birthDate': 'تاريخ الميلاد',
      'governorate': 'المحافظة',
      'gender': 'النوع',
      'expiryRadar': 'رادار الصلاحية',
      'expired': 'منتهية الصلاحية',
      'expiringSoon': 'تنتهي قريباً',
      'valid': 'سارية',
      'luhnValid': 'رقم صحيح (Luhn)',
      'luhnInvalid': 'رقم البطاقة غير صالح',
      'language': 'اللغة',
      'theme': 'المظهر',
      'darkMode': 'الوضع الداكن',
      'lightMode': 'الوضع الفاتح',
      'systemMode': 'تلقائي حسب النظام',
      'biometricUnlock': 'الفتح بالبصمة',
      'changePin': 'تغيير رمز PIN',
      'lockNow': 'قفل الخزنة الآن',
      'securityStatus': 'تشفير محلي AES-256 نشط',
      'privacyShield': 'درع الخصوصية نشط',
      'tapToFlip': 'اضغط لقلب البطاقة',
      'ocrNoText': 'لم يتم التعرف على أرقام في الصورة.',
    },
  };

  String t(String key) => _strings[locale.languageCode]?[key] ?? _strings['en']![key] ?? key;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) => ['en', 'ar'].contains(locale.languageCode);

  @override
  Future<AppLocalizations> load(Locale locale) async => AppLocalizations(locale);

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) => false;
}
""")

write_file("lib/core/security/encryption_service.dart", r"""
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
""")

write_file("lib/core/security/pin_security_service.dart", r"""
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
""")

write_file("lib/core/security/biometric_service.dart", r"""
import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _auth;

  BiometricService({LocalAuthentication? auth})
      : _auth = auth ?? LocalAuthentication();

  Future<bool> isAvailable() async {
    try {
      final canCheck = await _auth.canCheckBiometrics;
      final isSupported = await _auth.isDeviceSupported();
      return canCheck || isSupported;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate({required String reason}) async {
    try {
      final available = await isAvailable();
      if (!available) return false;
      return await _auth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
    } catch (_) {
      return false;
    }
  }
}
""")

write_file("lib/core/security/clipboard_security_service.dart", r"""
import 'dart:async';
import 'package:flutter/services.dart';

class ClipboardSecurityService {
  Timer? _clearTimer;

  Future<void> copyWithAutoClear(
    String text, {
    Duration duration = const Duration(seconds: 30),
  }) async {
    _clearTimer?.cancel();
    await Clipboard.setData(ClipboardData(text: text));
    _clearTimer = Timer(duration, () async {
      await Clipboard.setData(const ClipboardData(text: ''));
    });
  }

  void dispose() {
    _clearTimer?.cancel();
  }
}
""")

write_file("lib/core/security/masking_utils.dart", r"""
class MaskingUtils {
  static String maskCardNumber(String rawNumber) {
    final digits = rawNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 4) return digits;
    final last4 = digits.substring(digits.length - 4);
    return '•••• •••• •••• $last4';
  }

  static String formatCardNumber(String rawNumber) {
    final digits = rawNumber.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String maskIdNumber(String rawId) {
    final clean = rawId.trim();
    if (clean.length <= 4) return clean;
    final last4 = clean.substring(clean.length - 4);
    final hidden = '•' * (clean.length - 4);
    return '$hidden$last4';
  }
}
""")

write_file("lib/core/security/vault_lifecycle_guard.dart", r"""
import 'package:flutter/material.dart';

class VaultLifecycleGuard {
  late final AppLifecycleListener _listener;

  VaultLifecycleGuard({
    required VoidCallback onBackgrounded,
    required ValueChanged<bool> onPrivacyShieldChanged,
  }) {
    _listener = AppLifecycleListener(
      onStateChange: (AppLifecycleState state) {
        if (state == AppLifecycleState.inactive ||
            state == AppLifecycleState.hidden ||
            state == AppLifecycleState.paused ||
            state == AppLifecycleState.detached) {
          onPrivacyShieldChanged(true);
          if (state == AppLifecycleState.paused ||
              state == AppLifecycleState.hidden) {
            onBackgrounded();
          }
        } else if (state == AppLifecycleState.resumed) {
          onPrivacyShieldChanged(false);
        }
      },
    );
  }

  void dispose() {
    _listener.dispose();
  }
}
""")

write_file("lib/core/validators/luhn_validator.dart", r"""
class LuhnValidator {
  static bool isValid(String input) {
    final digits = input.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 12 || digits.length > 19) return false;

    int sum = 0;
    bool alternate = false;
    for (int i = digits.length - 1; i >= 0; i--) {
      int n = int.parse(digits[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) n -= 9;
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }
}
""")

write_file("lib/core/validators/bin_detector.dart", r"""
enum CardNetwork {
  meeza,
  visa,
  mastercard,
  amex,
  discover,
  jcb,
  unionPay,
  unknown,
}

class BinDetector {
  static CardNetwork detectNetwork(String cardNumber) {
    final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return CardNetwork.unknown;

    if (digits.length >= 6) {
      final bin6 = int.tryParse(digits.substring(0, 6));
      if (bin6 != null) {
        if (bin6 >= 507803 && bin6 <= 507810) {
          return CardNetwork.meeza;
        }
        if (bin6 >= 222100 && bin6 <= 272099) {
          return CardNetwork.mastercard;
        }
        if ((bin6 >= 622126 && bin6 <= 622925) ||
            (bin6 >= 644000 && bin6 <= 649999)) {
          return CardNetwork.discover;
        }
        if (bin6 >= 352800 && bin6 <= 358999) {
          return CardNetwork.jcb;
        }
      }
    }

    if (digits.startsWith('4')) return CardNetwork.visa;

    if (digits.length >= 2) {
      final prefix2 = int.tryParse(digits.substring(0, 2)) ?? 0;
      if (prefix2 >= 51 && prefix2 <= 55) return CardNetwork.mastercard;
      if (prefix2 == 34 || prefix2 == 37) return CardNetwork.amex;
      if (prefix2 == 62) return CardNetwork.unionPay;
      if (prefix2 == 65) return CardNetwork.discover;
    }

    if (digits.startsWith('6011')) return CardNetwork.discover;

    return CardNetwork.unknown;
  }

  static String networkLabel(CardNetwork network, {bool arabic = false}) {
    switch (network) {
      case CardNetwork.meeza:
        return arabic ? 'ميزة (Meeza)' : 'Meeza';
      case CardNetwork.visa:
        return arabic ? 'فيزا (Visa)' : 'Visa';
      case CardNetwork.mastercard:
        return arabic ? 'ماستركارد (Mastercard)' : 'Mastercard';
      case CardNetwork.amex:
        return arabic ? 'أمريكان إكسبريس' : 'American Express';
      case CardNetwork.discover:
        return 'Discover';
      case CardNetwork.jcb:
        return 'JCB';
      case CardNetwork.unionPay:
        return 'UnionPay';
      case CardNetwork.unknown:
        return arabic ? 'بطاقة أخرى' : 'Card';
    }
  }
}
""")

write_file("lib/core/validators/egyptian_id_parser.dart", r"""
class EgyptianIdInfo {
  final DateTime birthDate;
  final String governorateEn;
  final String governorateAr;
  final bool isMale;

  const EgyptianIdInfo({
    required this.birthDate,
    required this.governorateEn,
    required this.governorateAr,
    required this.isMale,
  });

  String genderLabel({bool arabic = false}) {
    if (arabic) return isMale ? 'ذكر' : 'أنثى';
    return isMale ? 'Male' : 'Female';
  }
}

class EgyptianIdParser {
  static const Map<String, List<String>> _governorates = {
    '01': ['Cairo', 'القاهرة'],
    '02': ['Alexandria', 'الإسكندرية'],
    '03': ['Port Said', 'بورسعيد'],
    '04': ['Suez', 'السويس'],
    '11': ['Damietta', 'دمياط'],
    '12': ['Dakahlia', 'الدقهلية'],
    '13': ['Sharqia', 'الشرقية'],
    '14': ['Qalyubia', 'القليوبية'],
    '15': ['Kafr El Sheikh', 'كفر الشيخ'],
    '16': ['Gharbia', 'الغربية'],
    '17': ['Monufia', 'المنوفية'],
    '18': ['Beheira', 'البحيرة'],
    '19': ['Ismailia', 'الإسماعيلية'],
    '21': ['Giza', 'الجيزة'],
    '22': ['Beni Suef', 'بني سويف'],
    '23': ['Fayoum', 'الفيوم'],
    '24': ['Minya', 'المنيا'],
    '25': ['Asyut', 'أسيوط'],
    '26': ['Sohag', 'سوهاج'],
    '27': ['Qena', 'قنا'],
    '28': ['Aswan', 'أسوان'],
    '29': ['Luxor', 'الأقصر'],
    '31': ['Red Sea', 'البحر الأحمر'],
    '32': ['New Valley', 'الوادي الجديد'],
    '33': ['Matrouh', 'مطروح'],
    '34': ['North Sinai', 'شمال سيناء'],
    '35': ['South Sinai', 'جنوب سيناء'],
    '88': ['Born Abroad', 'خارج الجمهورية'],
  };

  static EgyptianIdInfo? parse(String rawId) {
    final digits = rawId.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 14) return null;

    final centuryDigit = digits[0];
    if (centuryDigit != '2' && centuryDigit != '3') return null;
    final century = centuryDigit == '2' ? 1900 : 2000;

    final year = century + int.parse(digits.substring(1, 3));
    final month = int.parse(digits.substring(3, 5));
    final day = int.parse(digits.substring(5, 7));

    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final birthDate = DateTime(year, month, day);
    if (birthDate.year != year ||
        birthDate.month != month ||
        birthDate.day != day) {
      return null;
    }

    final govCode = digits.substring(7, 9);
    final govNames = _governorates[govCode];
    if (govNames == null) return null;

    final genderDigit = int.parse(digits[12]);
    final isMale = genderDigit.isOdd;

    return EgyptianIdInfo(
      birthDate: birthDate,
      governorateEn: govNames[0],
      governorateAr: govNames[1],
      isMale: isMale,
    );
  }
}
""")

write_file("lib/core/validators/expiry_radar.dart", r"""
enum ExpiryStatus { valid, expiringSoon, expired }

class ExpiryRadar {
  static DateTime? parseMonthYear(String mmYy) {
    final clean = mmYy.trim();
    final match = RegExp(r'^(\d{1,2})/(\d{2,4})$').firstMatch(clean);
    if (match == null) return null;
    final month = int.tryParse(match.group(1)!);
    var year = int.tryParse(match.group(2)!);
    if (month == null || year == null || month < 1 || month > 12) return null;
    if (year < 100) year += 2000;
    return DateTime(year, month + 1, 0, 23, 59, 59);
  }

  static ExpiryStatus evaluateDate(DateTime expiry, {DateTime? now}) {
    final current = now ?? DateTime.now();
    if (expiry.isBefore(current)) return ExpiryStatus.expired;
    final threshold = current.add(const Duration(days: 90));
    if (expiry.isBefore(threshold)) return ExpiryStatus.expiringSoon;
    return ExpiryStatus.valid;
  }

  static ExpiryStatus evaluateMonthYear(String mmYy, {DateTime? now}) {
    final parsed = parseMonthYear(mmYy);
    if (parsed == null) return ExpiryStatus.valid;
    return evaluateDate(parsed, now: now);
  }
}
""")

print("Part 2 complete!")

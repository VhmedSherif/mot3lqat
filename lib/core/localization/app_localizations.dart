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

# Mot3lqat (متعلقات) — v2.0.0

**Mot3lqat** is an offline-first, zero-knowledge Flutter digital vault for securely storing payment cards and national IDs on-device with AES-256 encryption, biometric & salted PIN authentication, Egyptian National ID intelligence, and payment BIN detection.

---

## Key Features (v2.0.0)

- **Zero-Knowledge Local Encryption:** All Hive boxes are encrypted locally using **AES-256** (`HiveAesCipher`) with a 256-bit key stored exclusively in hardware-backed `FlutterSecureStorage` and UUID record keys. Optional CVV storage.
- **Biometric & Salted PIN Vault Lock:** Supports fingerprint/biometric unlock (`local_auth`) and a **SHA-256 + random salt** PIN.
- **Background Privacy & Anti-Screenshot Protection:** Uses `AppLifecycleListener` for instant privacy shielding and auto-lock on backgrounding, paired with Android `FLAG_SECURE` (`FlutterFragmentActivity`) and `android:allowBackup="false"`.
- **Smart Masking & Clipboard Hygiene:** Card and ID numbers are masked by default with an **8-second temporary reveal** and **30-second automatic clipboard clearing** after copying.
- **Ephemeral On-Device OCR:** Scan cards or IDs with `google_mlkit_text_recognition` and `image_picker`; temporary camera files are deleted immediately after processing.
- **Egyptian National ID (14-Digit) Parser:** Automatically extracts date of birth, century, governorate, and gender from 14-digit Egyptian National IDs.
- **BIN & Luhn Intelligence:** Detects payment networks from the first 6 BIN digits—including **Meeza (507803–507810)**, Visa, Mastercard, American Express, Discover, JCB, and UnionPay—with Luhn checksum validation and an **Expiry Radar** for upcoming or expired documents.
- **AES-256 Encrypted Password Vault & Generator (v2.1.0):** Store account credentials in an encrypted Hive vault with categories (Social, Banking, Work, Email, Shopping, Other), favorites, search, copy-with-auto-clear, a cryptographically random **Password Generator** (length 8–32, character class toggles, similar-character exclusion), **Password Strength Analyzer** (entropy & score), and reused/weak password detection.
- **Bilingual & Material 3:** Full **Arabic (RTL)** and **English (LTR)** support with dark & light Material 3 themes (`#1C242B`, `#E68A1E`, `#5B9AA0`).

---

## Architecture

`lib/` follows **Feature-First Clean Architecture + MVVM**:

```text
lib/
├── core/
│   ├── localization/   # Bilingual AR (RTL) / EN (LTR) strings & locale state
│   ├── security/       # AES-256 Hive cipher, SHA-256+salt PIN, biometrics, clipboard & lifecycle guard
│   ├── theme/          # Material 3 dark & light themes
│   └── validators/     # Luhn, BIN detector (Meeza/Visa/MC/Amex), Egyptian National ID parser
└── features/
    ├── vault_lock/     # Lock screen, PIN setup/verify, biometric prompt
    ├── cards/          # Encrypted cards vault, 3D flip card, OCR, expiry radar
    ├── identities/     # Encrypted IDs vault, Egyptian ID intelligence, country picker, OCR
    └── settings/       # Language, theme, biometrics, PIN & security preferences
```

## License

Licensed under the [MIT License](LICENSE).

---

<details>
<summary><strong>ملخص عربي — نظرة عامة على الإصدار v2.0.0</strong></summary>

تطبيق **متعلقات (Mot3lqat)** هو خزنة رقمية محلية بالكامل (Offline-First Zero-Knowledge) لحفظ البطاقات البنكية وبطاقات الهوية بأعلى معايير الأمان:

- **تشفير محلي AES-256:** تشفير جميع بيانات Hive محلياً بمفتاح محفوظ في `FlutterSecureStorage` واستخدام `UUID` كمفتاح للسجلات مع حفظ رمز CVV اختيارياً.
- **قفل الخزنة وحماية الخلفية:** دعم البصمة (`local_auth`) ورمز PIN مشفّر بـ `SHA-256` مع Salt عشوائي، وقفل تلقائي وحجب للشاشة عند الخروج للخلفية عبر `AppLifecycleListener` مع `FLAG_SECURE` ومنع النسخ الاحتياطي السحابي (`android:allowBackup="false"`).
- **تقنيع البيانات ومسح الحافظة:** إخفاء أرقام البطاقات والهويات افتراضياً مع إمكانية الكشف المؤقت لمدة 8 ثوانٍ ومسح الحافظة تلقائياً بعد 30 ثانية من النسخ، وحذف صور الكاميرا المؤقتة فور الانتهاء من المسح الضوئي OCR.
- **الذكاء المحلي للبيانات:** تحليل الرقم القومي المصري (14 رقماً) لاستخراج تاريخ الميلاد والمحافظة والنوع تلقائياً، وكشف شبكات الدفع عبر أول 6 أرقام BIN (شاملاً بطاقات **ميزة** المصرية 507803–507810 وفيزا وماستركارد وأمريكان إكسبريس) مع خوارزمية Luhn ورادار تنبيه انتهاء الصلاحية.
- **واجهة ثنائية اللغة:** دعم كامل للعربية (RTL) والإنجليزية (LTR) بثيم Material 3 الداكن والفاتح.

</details>

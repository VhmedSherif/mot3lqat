import os
import shutil

def write_file(path, content):
    os.makedirs(os.path.dirname(path) or ".", exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(content.lstrip("\n"))

# 1. Delete exposed Firebase files
exposed_files = [
    "lib/firebase_options.dart",
    "android/app/google-services.json",
    "ios/Runner/GoogleService-Info.plist",
    "ios/firebase_app_id_file.json",
]
for fpath in exposed_files:
    if os.path.exists(fpath):
        os.remove(fpath)
        print(f"Deleted exposed file: {fpath}")

# Reset lib/ and test/ for clean Feature-First Clean Architecture + MVVM
shutil.rmtree("lib", ignore_errors=True)
shutil.rmtree("test", ignore_errors=True)
os.makedirs("lib", exist_ok=True)
os.makedirs("test", exist_ok=True)

# 2. .gitignore
write_file(".gitignore", r"""
# Miscellaneous
*.class
*.log
*.pyc
*.swp
.DS_Store
.atom/
.buildlog/
.history
.svn/
migrate_working_dir/

# IntelliJ related
*.iml
*.ipr
*.iws
.idea/

# VS Code related
.vscode/

# Flutter/Dart/Pub related
**/doc/api/
**/ios/Flutter/.last_build_id
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
.pub-cache/
.pub/
/build/

# Symbolication related
app.*.symbols

# Obfuscation related
app.*.map.json

# Android Studio will place build artifacts here
/android/app/debug
/android/app/profile
/android/app/release

# Firebase & Secrets (Never commit)
lib/firebase_options.dart
android/app/google-services.json
ios/Runner/GoogleService-Info.plist
ios/firebase_app_id_file.json
*.jks
*.keystore
android/key.properties
""")

# 3. pubspec.yaml
write_file("pubspec.yaml", r"""
name: mot3lqat
description: "Offline-first zero-knowledge Flutter digital vault for payment cards & national IDs."
publish_to: 'none'
version: 2.0.0+2

environment:
  sdk: '>=3.4.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  flutter_localizations:
    sdk: flutter
  hive: ^2.2.3
  hive_flutter: ^1.1.0
  flutter_secure_storage: ^9.2.2
  local_auth: ^2.3.0
  crypto: ^3.0.6
  uuid: ^4.5.1
  shared_preferences: ^2.3.3
  country_picker: ^2.0.27
  flip_card: ^0.7.0
  google_mlkit_text_recognition: ^0.14.0
  image_picker: ^1.1.2
  intl: any

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^5.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/icon.png
    - assets/images/
    - assets/background.png
    - assets/Illustration.png
""")

# 4. README.md
write_file("README.md", r"""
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
""")

# 5. Android configuration
write_file("android/settings.gradle", r"""
pluginManagement {
    def flutterSdkPath = {
        def properties = new Properties()
        file("local.properties").withInputStream { properties.load(it) }
        def flutterSdkPath = properties.getProperty("flutter.sdk")
        assert flutterSdkPath != null, "flutter.sdk not set in local.properties"
        return flutterSdkPath
    }()

    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id "dev.flutter.flutter-plugin-loader" version "1.0.0"
    id "com.android.application" version "8.7.0" apply false
    id "org.jetbrains.kotlin.android" version "2.0.21" apply false
}

include ":app"
""")

write_file("android/gradle/wrapper/gradle-wrapper.properties", r"""
distributionBase=GRADLE_USER_HOME
distributionPath=wrapper/dists
zipStoreBase=GRADLE_USER_HOME
zipStorePath=wrapper/dists
distributionUrl=https\://services.gradle.org/distributions/gradle-8.10.2-all.zip
""")

write_file("android/build.gradle", r"""
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

rootProject.buildDir = "../build"
subprojects {
    project.buildDir = "${rootProject.buildDir}/${project.name}"
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register("clean", Delete) {
    delete rootProject.buildDir
}
""")

write_file("android/app/build.gradle", r"""
import java.util.Properties

plugins {
    id "com.android.application"
    id "kotlin-android"
    id "dev.flutter.flutter-gradle-plugin"
}

def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    namespace "com.mot3lqat.kma.mot3lqat"
    compileSdk 35
    ndkVersion flutter.ndkVersion

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }

    defaultConfig {
        applicationId "com.mot3lqat.kma.mot3lqat"
        minSdk 23
        targetSdk 35
        versionCode flutter.versionCode
        versionName flutter.versionName
    }

    signingConfigs {
        release {
            if (keystorePropertiesFile.exists()) {
                keyAlias keystoreProperties.getProperty("keyAlias")
                keyPassword keystoreProperties.getProperty("keyPassword")
                storeFile file(keystoreProperties.getProperty("storeFile"))
                storePassword keystoreProperties.getProperty("storePassword")
            }
        }
    }

    buildTypes {
        release {
            if (keystorePropertiesFile.exists()) {
                signingConfig signingConfigs.release
            } else {
                signingConfig signingConfigs.debug
            }
            minifyEnabled false
            shrinkResources false
        }
    }
}

flutter {
    source "../.."
}
""")

write_file("android/app/src/main/AndroidManifest.xml", r"""
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.USE_BIOMETRIC" />
    <uses-permission android:name="android.permission.CAMERA" />

    <application
        android:label="@string/app_name"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:allowBackup="false"
        android:fullBackupContent="false">
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:taskAffinity=""
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            <meta-data
                android:name="io.flutter.embedding.android.NormalTheme"
                android:resource="@style/NormalTheme" />
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>
    <queries>
        <intent>
            <action android:name="android.intent.action.PROCESS_TEXT" />
            <data android:mimeType="text/plain" />
        </intent>
    </queries>
</manifest>
""")

write_file("android/app/src/main/res/values/strings.xml", r"""
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">Mot3lqat</string>
</resources>
""")

write_file("android/app/src/main/res/values-ar/strings.xml", r"""
<?xml version="1.0" encoding="utf-8"?>
<resources>
    <string name="app_name">متعلقات</string>
</resources>
""")

write_file("android/app/src/main/kotlin/com/mot3lqat/kma/mot3lqat/MainActivity.kt", r"""
package com.mot3lqat.kma.mot3lqat

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.setFlags(
            WindowManager.LayoutParams.FLAG_SECURE,
            WindowManager.LayoutParams.FLAG_SECURE
        )
    }
}
""")

print("Part 1 complete!")

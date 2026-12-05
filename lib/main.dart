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
import 'features/passwords/data/passwords_repository.dart';
import 'features/passwords/presentation/passwords_screen.dart';
import 'features/passwords/presentation/passwords_view_model.dart';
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


  final passwordsVm = PasswordsViewModel(
    repository: PasswordsRepository(encryptionService: encryptionService),
    clipboardService: clipboardService,
  );
  runApp(Mot3lqatApp(
    settingsVm: settingsVm,
    lockVm: lockVm,
    cardsVm: cardsVm,
    identitiesVm: identitiesVm,
    pinService: pinService,
    passwordsVm: passwordsVm,
  ));
}

class Mot3lqatApp extends StatefulWidget {
  final SettingsViewModel settingsVm;
  final VaultLockViewModel lockVm;
  final CardsViewModel cardsVm;
  final IdentitiesViewModel identitiesVm;
  final PasswordsViewModel passwordsVm;
  final PinSecurityService pinService;

  const Mot3lqatApp({
    super.key,
    required this.settingsVm,
    required this.passwordsVm,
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
      widget.passwordsVm.loadPasswords();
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
        widget.passwordsVm,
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
                PasswordsScreen(viewModel: widget.passwordsVm),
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
                icon: const Icon(Icons.password_outlined),
                selectedIcon: const Icon(Icons.password),
                label: loc.t('passwordsTab'),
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

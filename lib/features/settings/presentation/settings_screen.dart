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

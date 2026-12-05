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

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

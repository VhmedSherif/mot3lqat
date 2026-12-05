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

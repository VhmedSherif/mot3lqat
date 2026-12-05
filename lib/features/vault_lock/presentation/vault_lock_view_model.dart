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

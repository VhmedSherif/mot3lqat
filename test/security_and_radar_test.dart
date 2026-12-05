import 'package:flutter_test/flutter_test.dart';
import 'package:mot3lqat/core/security/masking_utils.dart';
import 'package:mot3lqat/core/security/pin_security_service.dart';
import 'package:mot3lqat/core/validators/expiry_radar.dart';

void main() {
  group('Security & ExpiryRadar', () {
    test('hashes and verifies PIN with random salt', () {
      final salt = PinSecurityService.generateSalt();
      final stored = PinSecurityService.hashPin('246810', salt);
      expect(PinSecurityService.verifyPinHash('246810', stored), isTrue);
      expect(PinSecurityService.verifyPinHash('000000', stored), isFalse);
    });

    test('masks card and ID numbers properly', () {
      expect(MaskingUtils.maskCardNumber('4111111111111234'), '•••• •••• •••• 1234');
      expect(MaskingUtils.maskIdNumber('29505150101234'), '••••••••••1234');
    });

    test('evaluates expiry radar statuses', () {
      final now = DateTime(2026, 12, 5);
      expect(ExpiryRadar.evaluateMonthYear('10/26', now: now), ExpiryStatus.expired);
      expect(ExpiryRadar.evaluateMonthYear('01/27', now: now), ExpiryStatus.expiringSoon);
      expect(ExpiryRadar.evaluateMonthYear('12/28', now: now), ExpiryStatus.valid);
    });
  });
}

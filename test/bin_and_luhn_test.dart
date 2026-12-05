import 'package:flutter_test/flutter_test.dart';
import 'package:mot3lqat/core/validators/bin_detector.dart';
import 'package:mot3lqat/core/validators/luhn_validator.dart';

void main() {
  group('BinDetector & LuhnValidator', () {
    test('detects Meeza BIN range 507803-507810', () {
      expect(BinDetector.detectNetwork('5078031234567890'), CardNetwork.meeza);
      expect(BinDetector.detectNetwork('5078109999999999'), CardNetwork.meeza);
    });

    test('detects Visa, Mastercard, and Amex', () {
      expect(BinDetector.detectNetwork('4111111111111111'), CardNetwork.visa);
      expect(BinDetector.detectNetwork('5500000000000004'), CardNetwork.mastercard);
      expect(BinDetector.detectNetwork('378282246310005'), CardNetwork.amex);
    });

    test('validates Luhn checksums accurately', () {
      expect(LuhnValidator.isValid('4111111111111111'), isTrue);
      expect(LuhnValidator.isValid('4111111111111112'), isFalse);
    });
  });
}

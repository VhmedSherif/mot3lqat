import 'package:flutter_test/flutter_test.dart';
import 'package:mot3lqat/core/security/password_generator.dart';
import 'package:mot3lqat/core/security/password_strength_analyzer.dart';

void main() {
  group('PasswordGenerator.generate', () {
    test('generates password with requested length and clamps bounds', () {
      expect(PasswordGenerator.generate().length, 16);
      expect(PasswordGenerator.generate(length: 4).length, 8);
      expect(PasswordGenerator.generate(length: 50).length, 32);
      expect(PasswordGenerator.generate(length: 20).length, 20);
    });

    test('includes selected character classes and excludes similar chars', () {
      final pwd = PasswordGenerator.generate(
        length: 24,
        includeUppercase: true,
        includeLowercase: true,
        includeNumbers: true,
        includeSymbols: true,
        excludeSimilar: true,
      );
      expect(RegExp(r'[A-Z]').hasMatch(pwd), isTrue);
      expect(RegExp(r'[a-z]').hasMatch(pwd), isTrue);
      expect(RegExp(r'[0-9]').hasMatch(pwd), isTrue);
      expect(RegExp(r'[!@#\$%^&*()\-_=+\[\]{}|;:,.<>?]').hasMatch(pwd), isTrue);
      for (final ch in ['i', 'l', '1', 'L', 'o', '0', 'O']) {
        expect(pwd.contains(ch), isFalse);
      }
    });

    test('falls back to lowercase when all character pools are disabled', () {
      final pwd = PasswordGenerator.generate(
        length: 12,
        includeUppercase: false,
        includeLowercase: false,
        includeNumbers: false,
        includeSymbols: false,
      );
      expect(pwd.length, 12);
      expect(RegExp(r'^[a-z]+$').hasMatch(pwd), isTrue);
    });
  });

  group('PasswordStrengthAnalyzer.analyze', () {
    test('classifies empty and weak passwords as weak', () {
      final emptyResult = PasswordStrengthAnalyzer.analyze('');
      expect(emptyResult.strength, PasswordStrength.weak);
      expect(emptyResult.score, 0.0);
      expect(emptyResult.entropyBits, 0.0);

      final shortResult = PasswordStrengthAnalyzer.analyze('1234');
      expect(shortResult.strength, PasswordStrength.weak);
    });

    test('classifies medium, strong, and veryStrong passwords', () {
      final mediumResult = PasswordStrengthAnalyzer.analyze('Abc12345');
      expect(mediumResult.strength, PasswordStrength.medium);

      final strongResult = PasswordStrengthAnalyzer.analyze('Abcdef12345!');
      expect(strongResult.strength, PasswordStrength.strong);

      final veryStrongResult =
          PasswordStrengthAnalyzer.analyze('A!b2C#d4E%f6G^h8');
      expect(veryStrongResult.strength, PasswordStrength.veryStrong);
      expect(veryStrongResult.score, 1.0);
    });
  });

  group('Reused password detection', () {
    test('findReusedPasswords and countReusedEntries detect duplicates', () {
      final passwords = [
        'UniquePass1!',
        'SharedPass#9',
        'SharedPass#9',
        '',
        '',
        'AnotherShared2@',
        'AnotherShared2@',
        'AnotherShared2@',
      ];
      final reused = PasswordStrengthAnalyzer.findReusedPasswords(passwords);
      expect(reused, {'SharedPass#9', 'AnotherShared2@'});
      expect(PasswordStrengthAnalyzer.countReusedEntries(passwords), 5);
    });

    test('returns empty set and zero when all passwords are unique', () {
      final passwords = ['FirstPass1!', 'SecondPass2@', 'ThirdPass3#'];
      expect(PasswordStrengthAnalyzer.findReusedPasswords(passwords), isEmpty);
      expect(PasswordStrengthAnalyzer.countReusedEntries(passwords), 0);
    });
  });
}

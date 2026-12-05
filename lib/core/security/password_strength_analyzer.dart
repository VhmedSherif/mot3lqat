import 'dart:math';

enum PasswordStrength { weak, medium, strong, veryStrong }

class PasswordStrengthResult {
  final PasswordStrength strength;
  final double score;
  final double entropyBits;

  const PasswordStrengthResult({
    required this.strength,
    required this.score,
    required this.entropyBits,
  });
}

class PasswordStrengthAnalyzer {
  static PasswordStrengthResult analyze(String password) {
    if (password.isEmpty) {
      return const PasswordStrengthResult(
        strength: PasswordStrength.weak,
        score: 0.0,
        entropyBits: 0.0,
      );
    }

    int poolSize = 0;
    final bool hasLower = RegExp(r'[a-z]').hasMatch(password);
    final bool hasUpper = RegExp(r'[A-Z]').hasMatch(password);
    final bool hasDigit = RegExp(r'[0-9]').hasMatch(password);
    final bool hasSymbol = RegExp(r'[^a-zA-Z0-9]').hasMatch(password);

    if (hasLower) poolSize += 26;
    if (hasUpper) poolSize += 26;
    if (hasDigit) poolSize += 10;
    if (hasSymbol) poolSize += 32;
    if (poolSize == 0) poolSize = 26;

    final double entropy = password.length * (log(poolSize) / ln2);

    int varietyCount = 0;
    if (hasLower) varietyCount++;
    if (hasUpper) varietyCount++;
    if (hasDigit) varietyCount++;
    if (hasSymbol) varietyCount++;

    final int uniqueChars = password.split('').toSet().length;
    final double uniqueRatio = uniqueChars / password.length;

    PasswordStrength strength;
    double score;

    if (password.length < 8 || entropy < 35 || varietyCount <= 1 || uniqueRatio < 0.35) {
      strength = PasswordStrength.weak;
      score = (entropy / 40).clamp(0.1, 0.3);
    } else if (password.length < 11 || entropy < 55 || varietyCount < 3) {
      strength = PasswordStrength.medium;
      score = 0.55;
    } else if (password.length < 14 || entropy < 75 || varietyCount < 4) {
      strength = PasswordStrength.strong;
      score = 0.8;
    } else {
      strength = PasswordStrength.veryStrong;
      score = 1.0;
    }

    return PasswordStrengthResult(
      strength: strength,
      score: score,
      entropyBits: entropy,
    );
  }

  static Set<String> findReusedPasswords(List<String> passwords) {
    final Map<String, int> counts = {};
    for (final p in passwords) {
      if (p.isEmpty) continue;
      counts[p] = (counts[p] ?? 0) + 1;
    }
    return counts.entries
        .where((e) => e.value > 1)
        .map((e) => e.key)
        .toSet();
  }

  static int countReusedEntries(List<String> passwords) {
    final reused = findReusedPasswords(passwords);
    return passwords.where((p) => reused.contains(p)).length;
  }
}

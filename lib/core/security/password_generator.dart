import 'dart:math';

class PasswordGenerator {
  static const String _upper = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ';
  static const String _lower = 'abcdefghijklmnopqrstuvwxyz';
  static const String _digits = '0123456789';
  static const String _symbols = '!@#\$%^&*()-_=+[]{}|;:,.<>?';
  static const String _similarChars = 'il1Lo0O';

  static String generate({
    int length = 16,
    bool includeUppercase = true,
    bool includeLowercase = true,
    bool includeNumbers = true,
    bool includeSymbols = true,
    bool excludeSimilar = true,
  }) {
    final int safeLength = length.clamp(8, 32);
    final List<String> pools = [];

    String filter(String s) => excludeSimilar
        ? s.split('').where((c) => !_similarChars.contains(c)).join()
        : s;

    if (includeUppercase) pools.add(filter(_upper));
    if (includeLowercase) pools.add(filter(_lower));
    if (includeNumbers) pools.add(filter(_digits));
    if (includeSymbols) pools.add(filter(_symbols));

    if (pools.isEmpty) {
      pools.add(filter(_lower));
    }

    final Random rng = Random.secure();
    final List<String> chars = [];

    for (final pool in pools) {
      if (pool.isNotEmpty) {
        chars.add(pool[rng.nextInt(pool.length)]);
      }
    }

    final String combined = pools.join();
    while (chars.length < safeLength) {
      chars.add(combined[rng.nextInt(combined.length)]);
    }

    chars.shuffle(rng);
    return chars.join();
  }
}

class MaskingUtils {
  static String maskCardNumber(String rawNumber) {
    final digits = rawNumber.replaceAll(RegExp(r'\D'), '');
    if (digits.length <= 4) return digits;
    final last4 = digits.substring(digits.length - 4);
    return '•••• •••• •••• $last4';
  }

  static String formatCardNumber(String rawNumber) {
    final digits = rawNumber.replaceAll(RegExp(r'\D'), '');
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(digits[i]);
    }
    return buffer.toString();
  }

  static String maskIdNumber(String rawId) {
    final clean = rawId.trim();
    if (clean.length <= 4) return clean;
    final last4 = clean.substring(clean.length - 4);
    final hidden = '•' * (clean.length - 4);
    return '$hidden$last4';
  }
}

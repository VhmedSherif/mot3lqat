enum ExpiryStatus { valid, expiringSoon, expired }

class ExpiryRadar {
  static DateTime? parseMonthYear(String mmYy) {
    final clean = mmYy.trim();
    final match = RegExp(r'^(\d{1,2})/(\d{2,4})$').firstMatch(clean);
    if (match == null) return null;
    final month = int.tryParse(match.group(1)!);
    var year = int.tryParse(match.group(2)!);
    if (month == null || year == null || month < 1 || month > 12) return null;
    if (year < 100) year += 2000;
    return DateTime(year, month + 1, 0, 23, 59, 59);
  }

  static ExpiryStatus evaluateDate(DateTime expiry, {DateTime? now}) {
    final current = now ?? DateTime.now();
    if (expiry.isBefore(current)) return ExpiryStatus.expired;
    final threshold = current.add(const Duration(days: 90));
    if (expiry.isBefore(threshold)) return ExpiryStatus.expiringSoon;
    return ExpiryStatus.valid;
  }

  static ExpiryStatus evaluateMonthYear(String mmYy, {DateTime? now}) {
    final parsed = parseMonthYear(mmYy);
    if (parsed == null) return ExpiryStatus.valid;
    return evaluateDate(parsed, now: now);
  }
}

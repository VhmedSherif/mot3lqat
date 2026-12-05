class EgyptianIdInfo {
  final DateTime birthDate;
  final String governorateEn;
  final String governorateAr;
  final bool isMale;

  const EgyptianIdInfo({
    required this.birthDate,
    required this.governorateEn,
    required this.governorateAr,
    required this.isMale,
  });

  String genderLabel({bool arabic = false}) {
    if (arabic) return isMale ? 'ذكر' : 'أنثى';
    return isMale ? 'Male' : 'Female';
  }
}

class EgyptianIdParser {
  static const Map<String, List<String>> _governorates = {
    '01': ['Cairo', 'القاهرة'],
    '02': ['Alexandria', 'الإسكندرية'],
    '03': ['Port Said', 'بورسعيد'],
    '04': ['Suez', 'السويس'],
    '11': ['Damietta', 'دمياط'],
    '12': ['Dakahlia', 'الدقهلية'],
    '13': ['Sharqia', 'الشرقية'],
    '14': ['Qalyubia', 'القليوبية'],
    '15': ['Kafr El Sheikh', 'كفر الشيخ'],
    '16': ['Gharbia', 'الغربية'],
    '17': ['Monufia', 'المنوفية'],
    '18': ['Beheira', 'البحيرة'],
    '19': ['Ismailia', 'الإسماعيلية'],
    '21': ['Giza', 'الجيزة'],
    '22': ['Beni Suef', 'بني سويف'],
    '23': ['Fayoum', 'الفيوم'],
    '24': ['Minya', 'المنيا'],
    '25': ['Asyut', 'أسيوط'],
    '26': ['Sohag', 'سوهاج'],
    '27': ['Qena', 'قنا'],
    '28': ['Aswan', 'أسوان'],
    '29': ['Luxor', 'الأقصر'],
    '31': ['Red Sea', 'البحر الأحمر'],
    '32': ['New Valley', 'الوادي الجديد'],
    '33': ['Matrouh', 'مطروح'],
    '34': ['North Sinai', 'شمال سيناء'],
    '35': ['South Sinai', 'جنوب سيناء'],
    '88': ['Born Abroad', 'خارج الجمهورية'],
  };

  static EgyptianIdInfo? parse(String rawId) {
    final digits = rawId.replaceAll(RegExp(r'\D'), '');
    if (digits.length != 14) return null;

    final centuryDigit = digits[0];
    if (centuryDigit != '2' && centuryDigit != '3') return null;
    final century = centuryDigit == '2' ? 1900 : 2000;

    final year = century + int.parse(digits.substring(1, 3));
    final month = int.parse(digits.substring(3, 5));
    final day = int.parse(digits.substring(5, 7));

    if (month < 1 || month > 12 || day < 1 || day > 31) return null;
    final birthDate = DateTime(year, month, day);
    if (birthDate.year != year ||
        birthDate.month != month ||
        birthDate.day != day) {
      return null;
    }

    final govCode = digits.substring(7, 9);
    final govNames = _governorates[govCode];
    if (govNames == null) return null;

    final genderDigit = int.parse(digits[12]);
    final isMale = genderDigit.isOdd;

    return EgyptianIdInfo(
      birthDate: birthDate,
      governorateEn: govNames[0],
      governorateAr: govNames[1],
      isMale: isMale,
    );
  }
}

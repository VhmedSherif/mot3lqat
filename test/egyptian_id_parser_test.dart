import 'package:flutter_test/flutter_test.dart';
import 'package:mot3lqat/core/validators/egyptian_id_parser.dart';

void main() {
  group('EgyptianIdParser', () {
    test('parses valid 14-digit 1990s Cairo male national ID', () {
      final info = EgyptianIdParser.parse('29505150101234');
      expect(info, isNotNull);
      expect(info!.birthDate, DateTime(1995, 5, 15));
      expect(info.governorateEn, 'Cairo');
      expect(info.governorateAr, 'القاهرة');
      expect(info.isMale, isTrue);
    });

    test('parses valid 2000s Alexandria female national ID', () {
      final info = EgyptianIdParser.parse('30211200201245');
      expect(info, isNotNull);
      expect(info!.birthDate, DateTime(2002, 11, 20));
      expect(info.governorateEn, 'Alexandria');
      expect(info.isMale, isFalse);
    });

    test('returns null for invalid length or century', () {
      expect(EgyptianIdParser.parse('12345'), isNull);
      expect(EgyptianIdParser.parse('19505150101234'), isNull);
    });
  });
}

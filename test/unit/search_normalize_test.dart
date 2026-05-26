import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_1_fellow4u_1/utils/search_normalize.dart';

void main() {
  group('search_normalize', () {
    test('đà nẵng khớp Da Nang trong tiêu đề tour', () {
      expect(
        textMatchesSearch('đà nẵng', 'Da Nang - Ba Na - Hoi An'),
        isTrue,
      );
    });

    test('chuỗi rỗng không lọc', () {
      expect(textMatchesSearch('', 'Anything'), isTrue);
      expect(textMatchesSearch('   ', 'Anything'), isTrue);
    });

    test('Thailand lọc đúng', () {
      expect(textMatchesSearch('thai', 'Thailand'), isTrue);
      expect(textMatchesSearch('tokyo', 'Thailand'), isFalse);
    });
  });
}

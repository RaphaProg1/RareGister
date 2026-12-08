import 'package:flutter_test/flutter_test.dart';
import 'package:raregister/core/utils/validators.dart';

void main() {
  group('Validators', () {
    test('validates login email and password', () {
      expect(Validators.email('driver@example.com'), isNull);
      expect(Validators.email('bad-email'), isNotNull);
      expect(Validators.password('rare1234'), isNull);
      expect(Validators.password('short'), isNotNull);
    });

    test('validates register username', () {
      expect(Validators.username('garage_91'), isNull);
      expect(Validators.username('ab'), isNotNull);
      expect(Validators.username('nome invalido'), isNotNull);
    });

    test('validates post year', () {
      expect(Validators.year('1998'), isNull);
      expect(Validators.year('1800'), isNotNull);
      expect(Validators.year('abc'), isNotNull);
    });
  });
}

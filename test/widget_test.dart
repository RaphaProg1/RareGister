import 'package:flutter_test/flutter_test.dart';
import 'package:raregister/app/raregister_app.dart';

void main() {
  test('RareGisterApp can be instantiated', () {
    const app = RareGisterApp();

    expect(app, isA<RareGisterApp>());
  });
}
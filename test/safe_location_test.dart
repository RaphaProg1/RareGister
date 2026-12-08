import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:raregister/core/utils/safe_location.dart';

void main() {
  test('SafeLocation rounds and offsets exact coordinates', () {
    final result = SafeLocation.approximate(
      latitude: -23.550520,
      longitude: -46.633308,
      random: Random(4),
    );

    expect(result.latitude, isNot(equals(-23.550520)));
    expect(result.longitude, isNot(equals(-46.633308)));
    expect((result.latitude - -23.55).abs(), lessThanOrEqualTo(.006));
    expect((result.longitude - -46.63).abs(), lessThanOrEqualTo(.006));
  });
}

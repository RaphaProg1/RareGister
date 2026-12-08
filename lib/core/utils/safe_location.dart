import 'dart:math';

class ApproximateLocation {
  const ApproximateLocation({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class SafeLocation {
  const SafeLocation._();

  static ApproximateLocation approximate({
    required double latitude,
    required double longitude,
    Random? random,
  }) {
    final rng = random ?? Random.secure();
    final roundedLat = _round(latitude, 2);
    final roundedLng = _round(longitude, 2);
    final offsetLat = (rng.nextDouble() - .5) / 100;
    final offsetLng = (rng.nextDouble() - .5) / 100;

    return ApproximateLocation(
      latitude: _round(roundedLat + offsetLat, 4),
      longitude: _round(roundedLng + offsetLng, 4),
    );
  }

  static double _round(double value, int decimals) {
    final mod = pow(10, decimals).toDouble();
    return (value * mod).round() / mod;
  }
}

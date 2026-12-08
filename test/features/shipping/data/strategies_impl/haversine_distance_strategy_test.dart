import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/strategies_impl/haversine_distance_strategy.dart';

void main() {
  final strategy = HaversineDistanceStrategy();

  test('el mismo punto está a 0 km', () {
    final km = strategy.calculateKm(
      lat1: 25.68,
      lng1: -100.31,
      lat2: 25.68,
      lng2: -100.31,
    );

    expect(km, 0);
  });

  test('un grado de latitud son unos 111.19 km', () {
    final km = strategy.calculateKm(lat1: 25, lng1: -100, lat2: 26, lng2: -100);

    expect(km, closeTo(111.19, 0.01));
  });
}
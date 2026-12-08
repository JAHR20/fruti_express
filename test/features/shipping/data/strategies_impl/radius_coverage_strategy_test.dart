import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/strategies_impl/radius_coverage_strategy.dart';

void main() {
  final strategy = RadiusCoverageStrategy();

  test('cubre hasta el límite del radio', () {
    expect(strategy.hasCoverage(distanceKm: 5, maxRadiusKm: 5), isTrue);
  });

  test('no cubre fuera del radio', () {
    expect(strategy.hasCoverage(distanceKm: 5.01, maxRadiusKm: 5), isFalse);
  });
}
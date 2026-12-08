import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/strategies_impl/distance_pricing_strategy.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final strategy = DistancePricingStrategy();
  final rates = [
    buildShippingRate(),
    buildShippingRate(
      id: 'r2',
      minDistanceKm: 3,
      maxDistanceKm: 6,
      cost: 3500,
    ),
  ];

  test('cobra la tarifa del rango', () {
    expect(strategy.getCost(distanceKm: 4, rates: rates), right(3500));
  });

  test('en el límite compartido gana la primera de la lista', () {
    expect(strategy.getCost(distanceKm: 3, rates: rates), right(2000));
  });

  test('falla si no hay tarifas activas', () {
    final result = strategy.getCost(
      distanceKm: 1,
      rates: [buildShippingRate(isActive: false)],
    );

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.noActiveRatesFound),
    );
  });

  test('falla si ninguna tarifa cubre la distancia', () {
    final result = strategy.getCost(distanceKm: 7, rates: rates);

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.noRateForDistance),
    );
  });
}
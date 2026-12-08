import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/services_impl/shipping_service_impl.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/strategies_impl/distance_pricing_strategy.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/strategies_impl/haversine_distance_strategy.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/strategies_impl/radius_coverage_strategy.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/enums/unavailable_reason.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

class _MockBranch extends Mock implements Branch {}

void main() {
  final service = ShippingServiceImpl(
    distanceStrategy: HaversineDistanceStrategy(),
    coverageStrategy: RadiusCoverageStrategy(),
    pricingStrategy: DistancePricingStrategy(),
  );
  final address = buildAddress();
  final config = buildShippingConfig();
  final rates = [buildShippingRate()];

  Branch buildBranch({double? latitude, double? longitude}) {
    final branch = _MockBranch();
    when(() => branch.id).thenReturn('b1');
    when(() => branch.latitude).thenReturn(latitude);
    when(() => branch.longitude).thenReturn(longitude);
    return branch;
  }

  Branch nearBranch() => buildBranch(
    latitude: address.latitude,
    longitude: address.longitude,
  );

  Branch farBranch() => buildBranch(
    latitude: address.latitude + 1,
    longitude: address.longitude,
  );

  group('calculateQuote', () {
    test('cotiza una dirección con cobertura', () {
      final quote = service
          .calculateQuote(
            branch: nearBranch(),
            address: address,
            config: config,
            rates: rates,
          )
          .toNullable()!;

      expect(quote.isAvailable, isTrue);
      expect(quote.shippingCost, 2000);
      expect(quote.distanceKm, 0);
    });

    test('marca fuera de cobertura y redondea la distancia', () {
      final quote = service
          .calculateQuote(
            branch: farBranch(),
            address: address,
            config: config,
            rates: rates,
          )
          .toNullable()!;

      expect(quote.isAvailable, isFalse);
      expect(quote.distanceKm, 111.19);
      expect(quote.reason, UnavailableReason.outOfCoverage);
    });

    test('no está disponible si el envío está inactivo', () {
      final quote = service
          .calculateQuote(
            branch: nearBranch(),
            address: address,
            config: config.copyWith(isActive: false),
            rates: rates,
          )
          .toNullable()!;

      expect(quote.isAvailable, isFalse);
      expect(quote.reason, UnavailableReason.branchWithoutShipping);
    });

    test('falla si la sucursal no tiene coordenadas', () {
      final result = service.calculateQuote(
        branch: buildBranch(),
        address: address,
        config: config,
        rates: rates,
      );

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.branchWithoutCoordinates),
      );
    });

    test('falla si no hay tarifas activas', () {
      final result = service.calculateQuote(
        branch: nearBranch(),
        address: address,
        config: config,
        rates: [],
      );

      expect(result.isLeft(), isTrue);
    });
  });

  group('validateCoverage', () {
    bool validate(Branch branch, {bool isActive = true}) =>
        service.validateCoverage(
          branch: branch,
          address: address,
          config: config.copyWith(isActive: isActive),
        );

    test('true dentro del radio', () {
      expect(validate(nearBranch()), isTrue);
    });

    test('false fuera del radio', () {
      expect(validate(farBranch()), isFalse);
    });

    test('false si el envío está inactivo', () {
      expect(validate(nearBranch(), isActive: false), isFalse);
    });

    test('false sin coordenadas', () {
      expect(validate(buildBranch()), isFalse);
    });
  });
}
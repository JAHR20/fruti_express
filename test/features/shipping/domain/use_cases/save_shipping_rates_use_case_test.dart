import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/shipping_rate.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/save_shipping_rates_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockShippingRepository repository;
  late SaveShippingRatesUseCase useCase;
  final first = buildShippingRate();
  final second = buildShippingRate(id: 'r2', minDistanceKm: 3, maxDistanceKm: 6);

  setUp(() {
    repository = MockShippingRepository();
    useCase = SaveShippingRatesUseCase(repository);
  });

  Future<Either<Failure, Unit>> save(
    List<ShippingRate> rates, {
    UserRole role = UserRole.admin,
  }) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        branchId: 'b1',
        rates: rates,
        maxRadiusKm: 6,
      )
      .run();

  test('guarda las tarifas ordenadas', () async {
    when(() => repository.saveRates(branchId: 'b1', rates: [first, second]))
        .thenReturn(TaskEither.right(unit));

    final result = await save([second, first]);

    expect(result, right(unit));
  });

  test('rechaza a quien no es admin', () async {
    final result = await save([first, second], role: UserRole.manager);

    expect(
      result.getLeft().toNullable(),
      const Failure.unauthorized(FailureCode.unauthorizedAccess),
    );
    verifyZeroInteractions(repository);
  });

  final invalid = {
    'hay un hueco': (
      [first, second.copyWith(minDistanceKm: 3.1)],
      FailureCode.ratesHaveGap,
    ),
    'no cubre todo el radio': (
      [first],
      FailureCode.ratesMustCoverFullRadius,
    ),
    'hay una tarifa de otra sucursal': (
      [first, second.copyWith(branchId: 'b2')],
      FailureCode.ratesBranchMismatch,
    ),
    'hay un costo negativo': (
      [first, second.copyWith(cost: -1)],
      FailureCode.invalidShippingCost,
    ),
  };
  invalid.forEach((caso, data) {
    test('rechaza si $caso', () async {
      final result = await save(data.$1);

      expect(result.getLeft().toNullable(), Failure.validation(data.$2));
      verifyZeroInteractions(repository);
    });
  });
}
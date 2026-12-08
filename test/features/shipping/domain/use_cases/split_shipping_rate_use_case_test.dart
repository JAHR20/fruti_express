import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/split_shipping_rate_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  const useCase = SplitShippingRateUseCase();
  final rates = [
    buildShippingRate(),
    buildShippingRate(id: 'r2', minDistanceKm: 3, maxDistanceKm: 6),
  ];

  split(double min, double max, {UserRole role = UserRole.admin}) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        branchId: 'b1',
        rates: rates,
        rateId: 'r1',
        name: 'Nueva',
        minKm: min,
        maxKm: max,
        costInCents: 2500,
      )
      .run();

  test('divide en tres tramos sin huecos', () async {
    final result = (await split(1, 2)).toNullable()!;

    expect(result.map((r) => r.minDistanceKm), [0, 1, 2, 3]);
    expect(result.map((r) => r.maxDistanceKm), [1, 2, 3, 6]);
    expect(result.map((r) => r.id), ['r1', '', '', 'r2']);
  });

  test('rechaza un rango fuera de la tarifa', () async {
    expect((await split(2, 4)).isLeft(), isTrue);
  });

  test('rechaza a quien no es admin', () async {
    expect((await split(1, 2, role: UserRole.manager)).isLeft(), isTrue);
  });
}
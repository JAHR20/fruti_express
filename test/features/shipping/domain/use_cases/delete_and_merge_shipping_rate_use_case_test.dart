import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/shipping_rate.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/delete_and_merge_shipping_rate_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  const useCase = DeleteAndMergeShippingRateUseCase();
  final rates = [
    buildShippingRate(),
    buildShippingRate(id: 'r2', minDistanceKm: 3, maxDistanceKm: 6),
  ];

  delete(
    String id, {
    List<ShippingRate>? list,
    UserRole role = UserRole.admin,
  }) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        branchId: 'b1',
        rates: list ?? rates,
        rateId: id,
      )
      .run();

  test('la siguiente absorbe el rango eliminado', () async {
    final result = (await delete('r1')).toNullable()!;

    expect(result.single.id, 'r2');
    expect(result.single.minDistanceKm, 0);
  });

  test('al borrar la última, la anterior absorbe el rango', () async {
    final result = (await delete('r2')).toNullable()!;

    expect(result.single.id, 'r1');
    expect(result.single.maxDistanceKm, 6);
  });

  test('no deja la sucursal sin tarifas', () async {
    expect((await delete('r1', list: [rates.first])).isLeft(), isTrue);
  });

  test('rechaza a quien no es admin', () async {
    expect((await delete('r1', role: UserRole.manager)).isLeft(), isTrue);
  });
}
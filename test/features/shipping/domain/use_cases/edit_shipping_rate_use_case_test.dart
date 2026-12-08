import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/edit_shipping_rate_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  const useCase = EditShippingRateUseCase();
  final rates = [
    buildShippingRate(),
    buildShippingRate(id: 'r2', minDistanceKm: 3, maxDistanceKm: 6),
  ];

  edit(String id, double min, double max, {UserRole role = UserRole.admin}) =>
      useCase
          .execute(
            currentUser: buildUserWithRole(role),
            branchId: 'b1',
            rates: rates,
            rateId: id,
            name: ' Centro ',
            minKm: min,
            maxKm: max,
            maxRadiusKm: 6,
            costInCents: 2500,
          )
          .run();

  test('cambia nombre y costo', () async {
    final result = (await edit('r1', 0, 3)).toNullable()!;

    expect(result.first.name, 'Centro');
    expect(result.first.cost, 2500);
  });

  test('la última tarifa siempre llega al radio máximo', () async {
    final result = (await edit('r2', 3, 5)).toNullable()!;

    expect(result.last.maxDistanceKm, 6);
  });

  test('no permite mover un límite compartido', () async {
    expect((await edit('r1', 0, 2)).isLeft(), isTrue);
  });

  test('rechaza a quien no es admin', () async {
    expect((await edit('r1', 0, 3, role: UserRole.manager)).isLeft(), isTrue);
  });
}
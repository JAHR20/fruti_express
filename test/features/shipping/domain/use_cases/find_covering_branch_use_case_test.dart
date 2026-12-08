import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/find_covering_branch_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  test('busca con las coordenadas y el C.P. de la dirección', () async {
    final repository = MockShippingRepository();
    final address = buildAddress();
    when(
      () => repository.findCoveringBranches(
        latitude: address.latitude,
        longitude: address.longitude,
        zipCode: address.zipCode,
      ),
    ).thenReturn(TaskEither.right([]));

    final result = await FindCoveringBranchUseCase(repository)
        .execute(address: address)
        .run();

    expect(result.toNullable(), isEmpty);
  });
}
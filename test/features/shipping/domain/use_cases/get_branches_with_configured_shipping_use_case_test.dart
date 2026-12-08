import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/get_branches_with_configured_shipping_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('devuelve las sucursales con envío configurado', () async {
    final repository = MockShippingRepository();
    when(repository.getBranchesWithConfiguredShipping)
        .thenReturn(TaskEither.right({'b1'}));

    final result =
        await GetBranchesWithConfiguredShippingUseCase(repository)
            .execute()
            .run();

    expect(result.toNullable(), {'b1'});
  });
}
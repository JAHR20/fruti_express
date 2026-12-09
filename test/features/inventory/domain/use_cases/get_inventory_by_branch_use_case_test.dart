import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/use_cases/get_inventory_by_branch_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockInventoryRepository repository;
  late GetInventoryByBranchUseCase useCase;

  setUp(() {
    repository = MockInventoryRepository();
    useCase = GetInventoryByBranchUseCase(repository);
  });

  test('devuelve el inventario de la sucursal', () async {
    final list = [buildInventory()];
    when(() => repository.getByBranch('b1'))
        .thenReturn(TaskEither.right(list));

    final result = await useCase.execute(branchId: 'b1').run();

    expect(result.toNullable(), list);
  });

  test('rechaza una sucursal vacía', () async {
    final result = await useCase.execute(branchId: ' ').run();

    expect(result.isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
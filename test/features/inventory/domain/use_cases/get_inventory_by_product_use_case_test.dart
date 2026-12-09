import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/use_cases/get_inventory_by_product_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockInventoryRepository repository;
  late GetInventoryByProductUseCase useCase;

  setUp(() {
    repository = MockInventoryRepository();
    useCase = GetInventoryByProductUseCase(repository);
  });

  test('devuelve el registro', () async {
    final inventory = buildInventory();
    when(() => repository.get(productId: 'p1', branchId: 'b1'))
        .thenReturn(TaskEither.right(inventory));

    final result =
        await useCase.execute(productId: 'p1', branchId: 'b1').run();

    expect(result.toNullable(), inventory);
  });

  test('falla si no existe el registro', () async {
    when(() => repository.get(productId: 'p1', branchId: 'b1'))
        .thenReturn(TaskEither.right(null));

    final result =
        await useCase.execute(productId: 'p1', branchId: 'b1').run();

    expect(
      result.getLeft().toNullable(),
      const Failure.notFound(FailureCode.inventoryRecordNotFound),
    );
  });

  test('rechaza ids vacíos', () async {
    final result = await useCase.execute(productId: '', branchId: 'b1').run();

    expect(result.isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
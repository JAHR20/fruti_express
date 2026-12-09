import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_products_by_branch_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockProductRepository repository;
  late GetProductsByBranchUseCase useCase;

  setUp(() {
    repository = MockProductRepository();
    useCase = GetProductsByBranchUseCase(repository: repository);
  });

  test('devuelve los productos de la sucursal', () async {
    final products = [buildProduct()];
    when(() => repository.getByBranch('b1'))
        .thenReturn(TaskEither.right(products));

    final result = await useCase.execute('b1').run();

    expect(result.toNullable(), products);
  });

  test('rechaza una sucursal vacía', () async {
    expect((await useCase.execute('').run()).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
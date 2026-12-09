import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_product_by_id_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockProductRepository repository;
  late GetProductByIdUseCase useCase;

  setUp(() {
    repository = MockProductRepository();
    useCase = GetProductByIdUseCase(repository: repository);
  });

  test('devuelve el producto', () async {
    final product = buildProduct();
    when(() => repository.getById('p1'))
        .thenReturn(TaskEither.right(product));

    final result = await useCase.execute(' p1 ').run();

    expect(result.toNullable(), product);
  });

  test('rechaza un id vacío', () async {
    expect((await useCase.execute(' ').run()).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_product_by_name_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockProductRepository repository;
  late GetProductByNameUseCase useCase;

  setUp(() {
    repository = MockProductRepository();
    useCase = GetProductByNameUseCase(repository: repository);
  });

  test('devuelve el producto', () async {
    final product = buildProduct();
    when(() => repository.getByName('Manzana'))
        .thenReturn(TaskEither.right(product));

    final result = await useCase.execute(' Manzana ').run();

    expect(result.toNullable(), product);
  });

  test('rechaza un nombre vacío', () async {
    expect((await useCase.execute(' ').run()).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_products_by_category_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockProductRepository repository;
  late GetProductsByCategoryUseCase useCase;

  setUp(() {
    repository = MockProductRepository();
    useCase = GetProductsByCategoryUseCase(repository: repository);
  });

  test('devuelve los productos de la categoría', () async {
    final products = [buildProduct()];
    when(() => repository.getByCategory('cat1', 'b1'))
        .thenReturn(TaskEither.right(products));

    final result = await useCase.execute('cat1', 'b1').run();

    expect(result.toNullable(), products);
  });

  test('rechaza datos vacíos', () async {
    expect((await useCase.execute('', 'b1').run()).isLeft(), isTrue);
    expect((await useCase.execute('cat1', ' ').run()).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
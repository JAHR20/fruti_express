import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/search_products_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockProductRepository repository;
  late SearchProductsUseCase useCase;

  setUp(() {
    repository = MockProductRepository();
    useCase = SearchProductsUseCase(repository: repository);
  });

  test('busca sin espacios sobrantes', () async {
    final products = [buildProduct()];
    when(() => repository.searchProducts('man', 'b1'))
        .thenReturn(TaskEither.right(products));

    final result = await useCase.execute(' man ', 'b1').run();

    expect(result.toNullable(), products);
  });

  test('rechaza datos vacíos', () async {
    expect((await useCase.execute(' ', 'b1').run()).isLeft(), isTrue);
    expect((await useCase.execute('man', '').run()).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
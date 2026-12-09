import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_all_products_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  test('devuelve todos los productos', () async {
    final repository = MockProductRepository();
    final products = [buildProduct()];
    when(repository.getAll).thenReturn(TaskEither.right(products));

    final result =
        await GetAllProductsUseCase(repository: repository).execute().run();

    expect(result.toNullable(), products);
  });
}
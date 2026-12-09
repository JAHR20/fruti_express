import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product_offers.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_offers_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockProductRepository repository;
  late GetOffersUseCase useCase;
  const offers = ProductOffers();

  setUp(() {
    repository = MockProductRepository();
    useCase = GetOffersUseCase(repository: repository);
  });

  test('manda la categoría sin espacios', () async {
    when(() => repository.getOffers('b1', categoryId: 'cat1'))
        .thenReturn(TaskEither.right(offers));

    final result = await useCase.execute(' b1 ', categoryId: ' cat1 ').run();

    expect(result.toNullable(), offers);
  });

  test('una categoría vacía se manda como null', () async {
    when(() => repository.getOffers('b1', categoryId: null))
        .thenReturn(TaskEither.right(offers));

    final result = await useCase.execute('b1', categoryId: '  ').run();

    expect(result.toNullable(), offers);
  });

  test('rechaza una sucursal vacía', () async {
    final result = await useCase.execute(' ').run();

    expect(result.isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
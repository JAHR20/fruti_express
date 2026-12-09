import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/entities/category.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/create_product_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

class _MockCategory extends Mock implements Category {}

void main() {
  late MockProductRepository repository;
  late MockCategoryRepository categories;
  late CreateProductUseCase useCase;

  setUpAll(() => registerFallbackValue(buildProduct()));

  setUp(() {
    repository = MockProductRepository();
    categories = MockCategoryRepository();
    useCase = CreateProductUseCase(
      repository: repository,
      categoryRepository: categories,
    );
    when(
      () => categories.getById('cat1'),
    ).thenReturn(TaskEither.right(_MockCategory()));
    when(
      () => repository.existsByName('Manzana'),
    ).thenReturn(TaskEither.right(false));
    when(
      () => repository.create(any()),
    ).thenReturn(TaskEither.right(buildProduct()));
  });

  create({
    String name = ' Manzana ',
    UserRole role = UserRole.admin,
    int price = 2500,
    int? comparison,
  }) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        categoryId: 'cat1',
        name: name,
        currentPrice: price,
        comparisonPrice: comparison,
        measurementUnit: MeasurementUnit.piece,
      )
      .run();

  test('rechaza un nombre vacío', () async {
    final result = await create(name: '   ');

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidProductName),
    );
    verifyZeroInteractions(repository);
  });

  test('crea el producto activo y con el nombre sin espacios', () async {
    expect((await create()).isRight(), isTrue);

    final sent =
        verify(() => repository.create(captureAny())).captured.single
            as Product;
    expect(sent.name, 'Manzana');
    expect(sent.isActive, isTrue);
  });

  test('rechaza a quien no es admin', () async {
    expect((await create(role: UserRole.manager)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });

  test('rechaza precios inválidos', () async {
    for (final result in [
      await create(price: 0),
      await create(comparison: 2000),
    ]) {
      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.invalidPrices),
      );
    }
    verifyZeroInteractions(repository);
  });

  test('rechaza una categoría que no existe', () async {
    when(() => categories.getById('cat1')).thenReturn(TaskEither.right(null));

    final result = await create();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.categoryNotFound),
    );
    verifyNever(() => repository.create(any()));
  });

  test('rechaza un nombre repetido', () async {
    when(
      () => repository.existsByName('Manzana'),
    ).thenReturn(TaskEither.right(true));

    final result = await create();

    expect(
      result.getLeft().toNullable(),
      const Failure.alreadyExists(FailureCode.productNameAlreadyExists),
    );
    verifyNever(() => repository.create(any()));
  });
}

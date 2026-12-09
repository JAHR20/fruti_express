import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/update_product_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockProductRepository repository;
  late MockCategoryRepository categories;
  late UpdateProductUseCase useCase;
  final product = buildProduct();

  setUpAll(() => registerFallbackValue(buildProduct()));

  setUp(() {
    repository = MockProductRepository();
    categories = MockCategoryRepository();
    useCase = UpdateProductUseCase(
      repository: repository,
      categoryRepository: categories,
    );
    when(() => repository.getById('p1')).thenReturn(TaskEither.right(product));
    when(() => repository.update(any())).thenReturn(TaskEither.right(product));
  });

  update({String name = 'Manzana', UserRole role = UserRole.admin}) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        productId: 'p1',
        categoryId: 'cat1',
        name: name,
        currentPrice: 3000,
        measurementUnit: MeasurementUnit.piece,
        isActive: true,
      )
      .run();

  test('rechaza un nombre vacío', () async {
    expect((await update(name: '   ')).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });

  test('actualiza sin revalidar nombre ni categoría iguales', () async {
    expect((await update()).isRight(), isTrue);

    verify(
      () => repository.update(product.copyWith(currentPrice: 3000)),
    ).called(1);
    verifyNever(() => repository.existsByName(any()));
    verifyZeroInteractions(categories);
  });

  test('rechaza cambiar a un nombre repetido', () async {
    when(
      () => repository.existsByName('Pera'),
    ).thenReturn(TaskEither.right(true));

    expect((await update(name: 'Pera')).isLeft(), isTrue);
    verifyNever(() => repository.update(any()));
  });

  test('rechaza a quien no es admin', () async {
    expect((await update(role: UserRole.manager)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}

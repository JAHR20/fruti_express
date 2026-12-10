import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/entities/category.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/update_category_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockCategoryRepository repository;
  late UpdateCategoryUseCase useCase;
  final original = buildCategory(parentCategoryId: 'root');

  setUpAll(() => registerFallbackValue(buildCategory()));

  setUp(() {
    repository = MockCategoryRepository();
    useCase = UpdateCategoryUseCase(repository);
    when(() => repository.getById('cat1'))
        .thenReturn(TaskEither.right(original));
    when(() => repository.update(any()))
        .thenReturn(TaskEither.right(original));
  });

  Future<Either<Failure, Category>> update({
    String? name,
    String? parent,
    UserRole role = UserRole.admin,
  }) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        categoryId: 'cat1',
        name: name,
        parentCategoryId: parent,
      )
      .run();

  test('cambia el nombre y conserva el resto', () async {
    when(() => repository.getByName('Verduras'))
        .thenReturn(TaskEither.right(null));

    final result = (await update(name: ' Verduras ')).toNullable()!;

    expect(result.name, 'Verduras');
    expect(result.parentCategoryId, 'root');
    expect(result.isActive, isTrue);
  });

  test('no revisa el nombre si no cambió', () async {
    await update(name: 'Frutas');

    verifyNever(() => repository.getByName(any()));
  });

  test('permite cambiar solo mayúsculas del mismo nombre', () async {
    when(() => repository.getByName('frutas'))
        .thenReturn(TaskEither.right(original));

    expect((await update(name: 'frutas')).isRight(), isTrue);
  });

  test('rechaza un nombre que usa otra categoría', () async {
    when(() => repository.getByName('Verduras'))
        .thenReturn(TaskEither.right(buildCategory(id: 'cat2')));

    final result = await update(name: 'Verduras');

    expect(
      result.getLeft().toNullable(),
      const Failure.alreadyExists(FailureCode.categoryNameAlreadyExists),
    );
    verifyNever(() => repository.update(any()));
  });

  test('rechaza ser su propia categoría padre', () async {
    final result = await update(parent: 'cat1');

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.categoryCannotBeItsOwnParent),
    );
  });

  test('rechaza un padre que no existe', () async {
    when(() => repository.getById('other')).thenReturn(TaskEither.right(null));

    final result = await update(parent: 'other');

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.parentCategoryNotFound),
    );
  });

  test('cambia de padre si el nuevo existe', () async {
    when(() => repository.getById('other'))
        .thenReturn(TaskEither.right(buildCategory(id: 'other')));

    final result = (await update(parent: 'other')).toNullable()!;

    expect(result.parentCategoryId, 'other');
  });

  test('falla si la categoría no existe', () async {
    when(() => repository.getById('cat1')).thenReturn(TaskEither.right(null));

    final result = await update(name: 'Verduras');

    expect(
      result.getLeft().toNullable(),
      const Failure.notFound(FailureCode.categoryNotFound),
    );
  });

  test('rechaza a quien no es admin', () async {
    expect((await update(role: UserRole.manager)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/entities/category.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/change_category_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockCategoryRepository repository;
  late ChangeCategoryStatusUseCase useCase;

  setUpAll(() => registerFallbackValue(buildCategory()));

  setUp(() {
    repository = MockCategoryRepository();
    useCase = ChangeCategoryStatusUseCase(repository);
    when(() => repository.getById('cat1'))
        .thenReturn(TaskEither.right(buildCategory()));
    when(() => repository.getByParentCategory('cat1'))
        .thenReturn(TaskEither.right([]));
    when(() => repository.update(any()))
        .thenReturn(TaskEither.right(buildCategory()));
  });

  Future<Either<Failure, Category>> change(
    bool newState, {
    UserRole role = UserRole.admin,
  }) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        categoryId: 'cat1',
        newState: newState,
      )
      .run();

  test('desactiva una categoría sin subcategorías activas', () async {
    final result = (await change(false)).toNullable()!;

    expect(result.isActive, isFalse);
    verify(() => repository.update(result)).called(1);
  });

  test('permite desactivar si las subcategorías ya están inactivas', () async {
    when(() => repository.getByParentCategory('cat1')).thenReturn(
      TaskEither.right([buildCategory(id: 'cat2', isActive: false)]),
    );

    expect((await change(false)).isRight(), isTrue);
  });

  test('rechaza desactivar con subcategorías activas', () async {
    when(() => repository.getByParentCategory('cat1'))
        .thenReturn(TaskEither.right([buildCategory(id: 'cat2')]));

    final result = await change(false);

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.categoryHasActiveSubcategories),
    );
    verifyNever(() => repository.update(any()));
  });

  test('al activar no revisa las subcategorías', () async {
    when(() => repository.getById('cat1'))
        .thenReturn(TaskEither.right(buildCategory(isActive: false)));

    final result = (await change(true)).toNullable()!;

    expect(result.isActive, isTrue);
    verifyNever(() => repository.getByParentCategory(any()));
  });

  test('rechaza si ya está en ese estado', () async {
    final result = await change(true);

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.categoryAlreadyInRequestedState),
    );
  });

  test('falla si la categoría no existe', () async {
    when(() => repository.getById('cat1')).thenReturn(TaskEither.right(null));

    final result = await change(false);

    expect(
      result.getLeft().toNullable(),
      const Failure.notFound(FailureCode.categoryNotFound),
    );
  });

  test('rechaza a quien no es admin', () async {
    expect((await change(false, role: UserRole.manager)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
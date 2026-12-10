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
  final original = buildCategory(
    parentCategoryId: 'root',
  ).copyWith(description: 'Frutas de temporada');

  setUpAll(() => registerFallbackValue(buildCategory()));

  setUp(() {
    repository = MockCategoryRepository();
    useCase = UpdateCategoryUseCase(repository);
    when(() => repository.getById('cat1'))
        .thenReturn(TaskEither.right(original));
    when(() => repository.getByParentCategory('cat1'))
        .thenReturn(TaskEither.right([]));
    when(() => repository.update(any()))
        .thenReturn(TaskEither.right(original));
  });

  Future<Either<Failure, Category>> update({
    String? name,
    String? description,
    String? parent,
    bool clearParent = false,
    bool? isActive,
    UserRole role = UserRole.admin,
  }) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        categoryId: 'cat1',
        name: name,
        description: description,
        parentCategoryId: parent,
        clearParent: clearParent,
        isActive: isActive,
      )
      .run();

  test('cambia el nombre y conserva el padre y el estado', () async {
    when(() => repository.getByName('Verduras'))
        .thenReturn(TaskEither.right(null));

    final result = (await update(name: ' Verduras ')).toNullable()!;

    expect(result.name, 'Verduras');
    expect(result.parentCategoryId, 'root');
    expect(result.isActive, isTrue);
  });

  test('reemplaza la descripción', () async {
    final result = (await update(description: 'Nueva')).toNullable()!;

    expect(result.description, 'Nueva');
  });

  test('quita la descripción cuando llega vacía', () async {
    final result = (await update()).toNullable()!;

    expect(result.description, isNull);
  });

  test('rechaza un nombre vacío', () async {
    final result = await update(name: '   ');

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidCategoryName),
    );
    verifyNever(() => repository.update(any()));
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

  group('categoría padre', () {
    test('rechaza ser su propia categoría padre', () async {
      final result = await update(parent: 'cat1');

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.categoryCannotBeItsOwnParent),
      );
    });

    test('rechaza un padre que no existe', () async {
      when(() => repository.getById('other'))
          .thenReturn(TaskEither.right(null));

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

    test('rechaza un padre que es una de sus subcategorías', () async {
      when(() => repository.getById('child')).thenReturn(
        TaskEither.right(buildCategory(id: 'child', parentCategoryId: 'cat1')),
      );

      final result = await update(parent: 'child');

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.categoryCannotBeItsOwnParent),
      );
      verifyNever(() => repository.update(any()));
    });

    test('rechaza un ciclo de varios niveles', () async {
      when(() => repository.getById('grandchild')).thenReturn(
        TaskEither.right(
          buildCategory(id: 'grandchild', parentCategoryId: 'child'),
        ),
      );
      when(() => repository.getById('child')).thenReturn(
        TaskEither.right(buildCategory(id: 'child', parentCategoryId: 'cat1')),
      );

      final result = await update(parent: 'grandchild');

      expect(result.isLeft(), isTrue);
      verifyNever(() => repository.update(any()));
    });

    test('la convierte en categoría principal con clearParent', () async {
      final result = (await update(clearParent: true)).toNullable()!;

      expect(result.parentCategoryId, isNull);
    });
  });

  group('estado', () {
    test('rechaza desactivar con subcategorías activas', () async {
      when(() => repository.getByParentCategory('cat1'))
          .thenReturn(TaskEither.right([buildCategory(id: 'cat2')]));

      final result = await update(isActive: false);

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.categoryHasActiveSubcategories),
      );
      verifyNever(() => repository.update(any()));
    });

    test('desactiva si no hay subcategorías activas', () async {
      final result = (await update(isActive: false)).toNullable()!;

      expect(result.isActive, isFalse);
    });

    test('no revisa subcategorías si no se desactiva', () async {
      await update(isActive: true);

      verifyNever(() => repository.getByParentCategory(any()));
    });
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
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/entities/category.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/create_category_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockCategoryRepository repository;
  late CreateCategoryUseCase useCase;

  setUpAll(() => registerFallbackValue(buildCategory()));

  setUp(() {
    repository = MockCategoryRepository();
    useCase = CreateCategoryUseCase(repository);
    when(() => repository.getByName('Frutas'))
        .thenReturn(TaskEither.right(null));
    when(() => repository.create(any()))
        .thenReturn(TaskEither.right(buildCategory()));
  });

  Future<Either<Failure, Category>> create({
    String name = ' Frutas ',
    String? parent,
    UserRole role = UserRole.admin,
  }) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        name: name,
        parentCategoryId: parent,
      )
      .run();

  test('crea la categoría activa y con el nombre sin espacios', () async {
    expect((await create()).isRight(), isTrue);

    final sent =
        verify(() => repository.create(captureAny())).captured.single
            as Category;
    expect(sent.name, 'Frutas');
    expect(sent.isActive, isTrue);
  });

  test('rechaza a quien no es admin', () async {
    expect((await create(role: UserRole.manager)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });

  test('rechaza un nombre vacío', () async {
    final result = await create(name: '   ');

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidCategoryName),
    );
    verifyZeroInteractions(repository);
  });

  test('rechaza un nombre repetido', () async {
    when(() => repository.getByName('Frutas'))
        .thenReturn(TaskEither.right(buildCategory()));

    final result = await create();

    expect(
      result.getLeft().toNullable(),
      const Failure.alreadyExists(FailureCode.categoryNameAlreadyExists),
    );
    verifyNever(() => repository.create(any()));
  });

  test('crea una subcategoría si el padre existe', () async {
    when(() => repository.getById('root'))
        .thenReturn(TaskEither.right(buildCategory(id: 'root')));

    expect((await create(parent: 'root')).isRight(), isTrue);
  });

  test('rechaza un padre que no existe', () async {
    when(() => repository.getById('root')).thenReturn(TaskEither.right(null));

    final result = await create(parent: 'root');

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.parentCategoryNotFound),
    );
    verifyNever(() => repository.create(any()));
  });
}
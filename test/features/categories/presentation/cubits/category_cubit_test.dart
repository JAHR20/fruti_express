import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/services/storage/storage_service.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/entities/category.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/change_category_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/create_category_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/get_active_categories_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/get_categories_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/update_category_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/upload_category_image_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/presentation/cubits/category_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

class _MockStorage extends Mock implements StorageService {}

void main() {
  late MockCategoryRepository repository;
  late _MockStorage storage;
  late CategoryCubit cubit;
  final admin = buildUserWithRole(UserRole.admin);
  final category = buildCategory().copyWith(description: 'Frutas de temporada');
  final image = XFile('foto.jpg');
  const failure = Failure.validation(FailureCode.invalidCategoryName);

  setUpAll(() => registerFallbackValue(buildCategory()));

  setUp(() {
    repository = MockCategoryRepository();
    storage = _MockStorage();
    cubit = CategoryCubit(
      createCategoryUseCase: CreateCategoryUseCase(repository),
      changeCategoryStatusUseCase: ChangeCategoryStatusUseCase(repository),
      updateCategoryUseCase: UpdateCategoryUseCase(repository),
      getCategoriesUseCase: GetCategoriesUseCase(repository),
      getActiveCategoriesUseCase: GetActiveCategoriesUseCase(repository),
      uploadCategoryImageUseCase: UploadCategoryImageUseCase(storage),
    );
    when(repository.getAll).thenReturn(TaskEither.right([category]));
    when(repository.getActive).thenReturn(TaskEither.right([category]));
    when(() => repository.getByName('Frutas'))
        .thenReturn(TaskEither.right(null));
    when(() => repository.getById('cat1'))
        .thenReturn(TaskEither.right(category));
    when(() => repository.getByParentCategory('cat1'))
        .thenReturn(TaskEither.right([]));
    when(() => repository.create(any()))
        .thenReturn(TaskEither.right(category));
    when(() => repository.update(any()))
        .thenReturn(TaskEither.right(category));
    when(
      () => storage.uploadImage(
        file: image,
        bucketName: 'categories',
        pathName: any(named: 'pathName'),
      ),
    ).thenAnswer((_) async => 'url');
  });

  tearDown(() => cubit.close());

  Future<void> create({XFile? selectedImage}) => cubit.createCategory(
    currentUser: admin,
    name: 'Frutas',
    selectedImage: selectedImage,
  );

  group('cargas', () {
    test('carga todas las categorías', () async {
      await cubit.loadCategories(admin);

      expect(cubit.state.categories, [category]);
      expect(cubit.state.isLoading, isFalse);
    });

    test('muestra el error de la carga', () async {
      when(repository.getAll).thenReturn(TaskEither.left(failure));

      await cubit.loadCategories(admin);

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.isLoading, isFalse);
    });

    test('carga las categorías activas', () async {
      await cubit.loadActiveCategories();

      expect(cubit.state.categories, [category]);
    });
  });

  group('createCategory', () {
    test('termina de recargar antes de regresar', () async {
      when(repository.getAll).thenReturn(TaskEither.right([]));
      await cubit.loadCategories(admin);
      when(repository.getAll).thenReturn(TaskEither.right([category]));

      await create();

      expect(cubit.state.categories, [category]);
      expect(cubit.state.operationSuccessful, isTrue);
      expect(cubit.state.isSavingOperation, isFalse);
    });

    test('sube la imagen y manda su URL', () async {
      await create(selectedImage: image);

      final sent =
          verify(() => repository.create(captureAny())).captured.single
              as Category;
      expect(sent.imageUrl, 'url');
    });

    test('no crea la categoría si falla la imagen', () async {
      when(
        () => storage.uploadImage(
          file: image,
          bucketName: 'categories',
          pathName: any(named: 'pathName'),
        ),
      ).thenThrow(Exception('sin red'));

      await create(selectedImage: image);

      expect(cubit.state.operationError, isNotNull);
      expect(cubit.state.isSavingOperation, isFalse);
      verifyNever(() => repository.create(any()));
    });

    test('muestra el error si no se puede crear', () async {
      await cubit.createCategory(currentUser: admin, name: '  ');

      expect(cubit.state.operationError, isNotNull);
      expect(cubit.state.isSavingOperation, isFalse);
    });

    test('un doble toque crea una sola vez', () async {
      final response = Completer<Either<Failure, Category>>();
      when(() => repository.create(any()))
          .thenReturn(TaskEither(() => response.future));

      final firstTap = create();
      final secondTap = create();
      response.complete(right(category));
      await Future.wait([firstTap, secondTap]);

      verify(() => repository.create(any())).called(1);
    });
  });

  group('updateCategory', () {
    test('quita la descripción si llega vacía y recarga', () async {
      await cubit.updateCategory(currentUser: admin, categoryId: 'cat1');

      final sent =
          verify(() => repository.update(captureAny())).captured.single
              as Category;
      expect(sent.description, isNull);
      expect(cubit.state.categories, [category]);
      expect(cubit.state.operationSuccessful, isTrue);
      expect(cubit.state.processingCategoryId, isNull);
    });

    test('conserva la lista si falla', () async {
      await cubit.loadCategories(admin);

      await cubit.updateCategory(
        currentUser: admin,
        categoryId: 'cat1',
        name: '  ',
      );

      expect(cubit.state.operationError, isNotNull);
      expect(cubit.state.categories, [category]);
      expect(cubit.state.processingCategoryId, isNull);
    });

    test('un doble toque edita una sola vez', () async {
      final response = Completer<Either<Failure, Category>>();
      when(() => repository.update(any()))
          .thenReturn(TaskEither(() => response.future));

      final firstTap = cubit.updateCategory(
        currentUser: admin,
        categoryId: 'cat1',
      );
      final secondTap = cubit.updateCategory(
        currentUser: admin,
        categoryId: 'cat1',
      );
      response.complete(right(category));
      await Future.wait([firstTap, secondTap]);

      verify(() => repository.update(any())).called(1);
    });
  });

  group('changeCategoryStatus', () {
    Future<void> change() => cubit.changeCategoryStatus(
      currentUser: admin,
      categoryId: 'cat1',
      newState: false,
    );

    test('desactiva y recarga antes de regresar', () async {
      await change();

      expect(cubit.state.operationSuccessful, isTrue);
      expect(cubit.state.categories, [category]);
      verify(repository.getAll).called(1);
    });

    test('muestra el error si ya estaba en ese estado', () async {
      when(() => repository.getById('cat1')).thenReturn(
        TaskEither.right(buildCategory(isActive: false)),
      );

      await change();

      expect(cubit.state.operationError, isNotNull);
      expect(cubit.state.processingCategoryId, isNull);
    });

    test('un doble toque cambia el estado una sola vez', () async {
      final response = Completer<Either<Failure, Category>>();
      when(() => repository.update(any()))
          .thenReturn(TaskEither(() => response.future));

      final firstTap = change();
      final secondTap = change();
      response.complete(right(category));
      await Future.wait([firstTap, secondTap]);

      verify(() => repository.update(any())).called(1);
    });
  });
}
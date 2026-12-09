import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/entities/category.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/change_product_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/create_product_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_all_products_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/update_product_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/upload_product_image_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/admin/cubits/admin_products_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fakes.dart';
import '../../../../../helpers/mocks.dart';

class _MockCategory extends Mock implements Category {}

void main() {
  late MockProductRepository repository;
  late MockCategoryRepository categories;
  late AdminProductsCubit cubit;
  final admin = buildUserWithRole(UserRole.admin);
  final apple = buildProduct();
  final pear = buildProduct().copyWith(id: 'p2', name: 'Pera');
  const failure = Failure.validation(FailureCode.invalidProductName);

  setUpAll(() {
    registerFallbackValue(buildProduct());
    registerFallbackValue(File('x.jpg'));
  });

  setUp(() {
    repository = MockProductRepository();
    categories = MockCategoryRepository();
    cubit = AdminProductsCubit(
      updateProductUseCase: UpdateProductUseCase(
        repository: repository,
        categoryRepository: categories,
      ),
      changeProductStatusUseCase: ChangeProductStatusUseCase(
        repository: repository,
      ),
      createProductUseCase: CreateProductUseCase(
        repository: repository,
        categoryRepository: categories,
      ),
      getAllProductsUseCase: GetAllProductsUseCase(repository: repository),
      uploadProductImageUseCase: UploadProductImageUseCase(
        repository: repository,
      ),
    );
    when(repository.getAll).thenReturn(TaskEither.right([apple, pear]));
    when(() => categories.getById('cat1'))
        .thenReturn(TaskEither.right(_MockCategory()));
    when(() => repository.existsByName(any()))
        .thenReturn(TaskEither.right(false));
    when(() => repository.getById('p1')).thenReturn(TaskEither.right(apple));
    when(() => repository.update(any())).thenReturn(TaskEither.right(apple));
    when(() => repository.create(any())).thenReturn(TaskEither.right(apple));
    when(() => repository.uploadImage(any(), any()))
        .thenReturn(TaskEither.right('url'));
  });

  tearDown(() => cubit.close());

  Future<void> create({File? image}) => cubit.createProduct(
    currentUser: admin,
    categoryId: 'cat1',
    name: 'Manzana',
    currentPrice: 2500,
    measurementUnit: MeasurementUnit.piece,
    imageFile: image,
  );

  Future<void> update() => cubit.updateProduct(
    currentUser: admin,
    productId: 'p1',
    categoryId: 'cat1',
    name: 'Manzana',
    currentPrice: 3000,
    measurementUnit: MeasurementUnit.piece,
    isActive: true,
  );

  group('loadAllProducts', () {
    test('carga los productos', () async {
      await cubit.loadAllProducts();

      expect(cubit.state.products, [apple, pear]);
      expect(cubit.state.isLoading, isFalse);
    });

    test('muestra el error', () async {
      when(repository.getAll).thenReturn(TaskEither.left(failure));

      await cubit.loadAllProducts();

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.isLoading, isFalse);
    });
  });

  group('filterProductsByName', () {
    setUp(() async => cubit.loadAllProducts());

    test('filtra por nombre sin importar mayúsculas', () {
      cubit.filterProductsByName(' MAN ');

      expect(cubit.state.products, [apple]);
    });

    test('filtra por id', () {
      cubit.filterProductsByName('p2');

      expect(cubit.state.products, [pear]);
    });

    test('un texto vacío muestra todos', () {
      cubit.filterProductsByName('man');
      cubit.filterProductsByName('  ');

      expect(cubit.state.products, [apple, pear]);
    });
  });

  group('createProduct', () {
    test('agrega el producto y lo encuentra al filtrar', () async {
      when(repository.getAll).thenReturn(TaskEither.right([]));
      await cubit.loadAllProducts();

      await create();
      cubit.filterProductsByName('manz');

      expect(cubit.state.operationSuccessful, isTrue);
      expect(cubit.state.products, [apple]);
    });

    test('sube la imagen y manda su URL', () async {
      await create(image: File('foto.jpg'));

      final sent =
          verify(() => repository.create(captureAny())).captured.single
              as Product;
      expect(sent.imageUrl, 'url');
    });

    test('no crea el producto si falla la imagen', () async {
      when(() => repository.uploadImage(any(), any()))
          .thenReturn(TaskEither.left(failure));

      await create(image: File('foto.jpg'));

      expect(cubit.state.operationError, isNotNull);
      expect(cubit.state.isSavingOperation, isFalse);
      verifyNever(() => repository.create(any()));
    });

    test('muestra el error si no se puede crear', () async {
      when(() => repository.create(any()))
          .thenReturn(TaskEither.left(failure));

      await create();

      expect(cubit.state.operationError, isNotNull);
      expect(cubit.state.isSavingOperation, isFalse);
    });

    test('un doble toque crea una sola vez', () async {
      final response = Completer<Either<Failure, Product>>();
      when(() => repository.create(any()))
          .thenReturn(TaskEither(() => response.future));

      final firstTap = create();
      final secondTap = create();
      response.complete(right(apple));
      await Future.wait([firstTap, secondTap]);

      verify(() => repository.create(any())).called(1);
    });
  });

  group('updateProduct', () {
    test('termina de recargar antes de regresar', () async {
      await cubit.loadAllProducts();
      when(repository.getAll).thenReturn(TaskEither.right([pear]));

      await update();

      expect(cubit.state.products, [pear]);
      expect(cubit.state.operationSuccessful, isTrue);
    });

    test('muestra el error y conserva la lista', () async {
      await cubit.loadAllProducts();
      when(() => repository.update(any()))
          .thenReturn(TaskEither.left(failure));

      await update();

      expect(cubit.state.operationError, isNotNull);
      expect(cubit.state.processingProductId, isNull);
      expect(cubit.state.products, [apple, pear]);
    });
  });

  group('changeProductStatus', () {
    test('desactiva y recarga antes de regresar', () async {
      await cubit.loadAllProducts();
      when(repository.getAll).thenReturn(TaskEither.right([pear]));

      await cubit.changeProductStatus(
        currentUser: admin,
        productId: 'p1',
        newState: false,
      );

      expect(cubit.state.products, [pear]);
      expect(cubit.state.operationSuccessful, isTrue);
    });

    test('muestra el error si ya estaba en ese estado', () async {
      await cubit.changeProductStatus(
        currentUser: admin,
        productId: 'p1',
        newState: true,
      );

      expect(cubit.state.operationError, isNotNull);
      expect(cubit.state.processingProductId, isNull);
    });
  });
}
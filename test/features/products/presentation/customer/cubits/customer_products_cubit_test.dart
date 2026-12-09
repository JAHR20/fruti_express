import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product_offers.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_offers_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_product_by_id_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_product_by_name_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_products_by_branch_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/get_products_by_category_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/search_products_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/watch_inventory_changes_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/fakes.dart';
import '../../../../../helpers/mocks.dart';

void main() {
  late MockProductRepository repository;
  late StreamController<void> changes;
  late CustomerProductsCubit cubit;
  final apple = buildProduct();
  final pear = buildProduct().copyWith(id: 'p2', name: 'Pera');
  const failure = Failure.validation(FailureCode.invalidBranchId);

  setUp(() {
    repository = MockProductRepository();
    changes = StreamController<void>.broadcast(sync: true);
    cubit = CustomerProductsCubit(
      getProductByIdUseCase: GetProductByIdUseCase(repository: repository),
      getProductByNameUseCase: GetProductByNameUseCase(repository: repository),
      getProductsByCategoryUseCase: GetProductsByCategoryUseCase(
        repository: repository,
      ),
      searchProductsUseCase: SearchProductsUseCase(repository: repository),
      getProductsByBranchUseCase: GetProductsByBranchUseCase(
        repository: repository,
      ),
      watchInventoryChangesUseCase: WatchInventoryChangesUseCase(
        repository: repository,
      ),
      getOffersUseCase: GetOffersUseCase(repository: repository),
    );
    when(() => repository.watchInventoryChanges(any()))
        .thenAnswer((_) => changes.stream);
    when(() => repository.getByBranch('b1'))
        .thenReturn(TaskEither.right([apple]));
    when(() => repository.getByBranch('b2'))
        .thenReturn(TaskEither.right([pear]));
    when(() => repository.getByCategory('cat1', 'b1'))
        .thenReturn(TaskEither.right([pear]));
    when(() => repository.getOffers('b1', categoryId: null))
        .thenReturn(TaskEither.right(ProductOffers(products: [apple])));
  });

  tearDown(() async {
    await cubit.close();
    await changes.close();
  });

  group('cargas', () {
    test('carga los productos de la sucursal', () async {
      await cubit.loadProductsByBranch('b1');

      expect(cubit.state.products, [apple]);
      expect(cubit.state.branchId, 'b1');
      expect(cubit.state.isLoading, isFalse);
    });

    test('muestra el error de la carga', () async {
      when(() => repository.getByBranch('b1'))
          .thenReturn(TaskEither.left(failure));

      await cubit.loadProductsByBranch('b1');

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.isLoading, isFalse);
    });

    test('carga una categoría', () async {
      await cubit.loadProductsByCategory('cat1', 'b1');

      expect(cubit.state.products, [pear]);
      expect(cubit.state.currentCategoryId, 'cat1');
    });

    test('cargar la sucursal limpia la categoría', () async {
      await cubit.loadProductsByCategory('cat1', 'b1');

      await cubit.loadProductsByBranch('b1');

      expect(cubit.state.currentCategoryId, isNull);
    });

    test('carga las ofertas', () async {
      await cubit.loadOffers('b1');

      expect(cubit.state.products, [apple]);
      expect(cubit.state.isOffersMode, isTrue);
      expect(cubit.state.offersCategoryUnavailable, isFalse);
    });
  });

  group('respuestas atrasadas', () {
    test('una carga vieja no pisa a la nueva', () async {
      final slow = Completer<Either<Failure, List<Product>>>();
      when(() => repository.getByBranch('b1'))
          .thenReturn(TaskEither(() => slow.future));

      final first = cubit.loadProductsByBranch('b1');
      await cubit.loadProductsByBranch('b2');
      slow.complete(right([apple]));
      await first;

      expect(cubit.state.products, [pear]);
    });

    test('una búsqueda vieja no pisa a la nueva', () async {
      final slow = Completer<Either<Failure, List<Product>>>();
      when(() => repository.searchProducts('a', 'b1'))
          .thenReturn(TaskEither(() => slow.future));
      when(() => repository.searchProducts('ap', 'b1'))
          .thenReturn(TaskEither.right([apple]));

      final first = cubit.search('a', 'b1');
      await cubit.search('ap', 'b1');
      slow.complete(right([pear]));
      await first;

      expect(cubit.state.products, [apple]);
    });

    test('no emite si se cierra antes de la respuesta', () async {
      final slow = Completer<Either<Failure, List<Product>>>();
      when(() => repository.getByBranch('b1'))
          .thenReturn(TaskEither(() => slow.future));

      final loading = cubit.loadProductsByBranch('b1');
      await cubit.close();
      slow.complete(right([apple]));

      await expectLater(loading, completes);
    });
  });

  group('búsqueda', () {
    test('muestra los resultados', () async {
      when(() => repository.searchProducts('man', 'b1'))
          .thenReturn(TaskEither.right([apple]));

      await cubit.search(' man ', 'b1');

      expect(cubit.state.products, [apple]);
    });

    test('un texto vacío limpia la lista sin buscar', () async {
      await cubit.loadProductsByBranch('b1');

      await cubit.search('  ', 'b1');

      expect(cubit.state.products, isEmpty);
      verifyNever(() => repository.searchProducts(any(), any()));
    });
  });

  group('detalle', () {
    test('carga el producto por id', () async {
      when(() => repository.getById('p1'))
          .thenReturn(TaskEither.right(apple));

      await cubit.loadProductById('p1');

      expect(cubit.state.productDetail, apple);
    });

    test('muestra el error si no se encuentra', () async {
      await cubit.loadProductById(' ');

      expect(cubit.state.productDetail, isNull);
      expect(cubit.state.errorMessage, isNotNull);
    });

    test('busca por nombre y lo deja como detalle', () async {
      when(() => repository.getByName('Manzana'))
          .thenReturn(TaskEither.right(apple));

      await cubit.searchProductByName(' Manzana ');

      expect(cubit.state.products, [apple]);
      expect(cubit.state.productDetail, apple);
    });

    test('un nombre vacío no hace nada', () async {
      await cubit.searchProductByName('  ');

      verifyNever(() => repository.getByName(any()));
    });
  });

  group('inventario en tiempo real', () {
    test('recarga la sucursal', () async {
      await cubit.loadProductsByBranch('b1');

      changes.add(null);
      await pumpEventQueue();

      verify(() => repository.getByBranch('b1')).called(2);
    });

    test('recarga la categoría abierta', () async {
      await cubit.loadProductsByCategory('cat1', 'b1');

      changes.add(null);
      await pumpEventQueue();

      verify(() => repository.getByCategory('cat1', 'b1')).called(2);
    });

    test('recarga las ofertas', () async {
      await cubit.loadOffers('b1');

      changes.add(null);
      await pumpEventQueue();

      verify(() => repository.getOffers('b1', categoryId: null)).called(2);
    });

    test('deja de escuchar al cerrar', () async {
      await cubit.loadProductsByBranch('b1');
      await cubit.close();

      changes.add(null);
      await pumpEventQueue();

      verify(() => repository.getByBranch('b1')).called(1);
    });
  });
}
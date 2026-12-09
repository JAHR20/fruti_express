import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/products/data/models/product_model.dart';
import 'package:fruti_express_jahr_admin/features/products/data/repositories_impl/product_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockProductRemoteDataSource dataSource;
  late ProductRepositoryImpl repository;
  final product = buildProduct();
  final model = ProductModelX.fromDomain(product);

  setUp(() {
    dataSource = MockProductRemoteDataSource();
    repository = ProductRepositoryImpl(dataSource);
  });

  test('las listas devuelven entidades', () async {
    when(dataSource.getAll).thenAnswer((_) async => [model]);
    when(() => dataSource.getByBranch('b1')).thenAnswer((_) async => [model]);
    when(() => dataSource.getByCategory('cat1', 'b1'))
        .thenAnswer((_) async => [model]);
    when(() => dataSource.searchProducts('man', 'b1'))
        .thenAnswer((_) async => [model]);

    for (final task in [
      repository.getAll(),
      repository.getByBranch('b1'),
      repository.getByCategory('cat1', 'b1'),
      repository.searchProducts('man', 'b1'),
    ]) {
      expect((await task.run()).toNullable(), [product]);
    }
  });

  test('getById y getByName devuelven la entidad', () async {
    when(() => dataSource.getById('p1')).thenAnswer((_) async => model);
    when(() => dataSource.getByName('Manzana'))
        .thenAnswer((_) async => model);

    expect((await repository.getById('p1').run()).toNullable(), product);
    expect(
      (await repository.getByName('Manzana').run()).toNullable(),
      product,
    );
  });

  test('getById y getByName fallan si no existe', () async {
    when(() => dataSource.getById('p1')).thenAnswer((_) async => null);
    when(() => dataSource.getByName('Manzana')).thenAnswer((_) async => null);

    expect((await repository.getById('p1').run()).isLeft(), isTrue);
    expect((await repository.getByName('Manzana').run()).isLeft(), isTrue);
  });

  test('create, update y existsByName devuelven la respuesta', () async {
    when(() => dataSource.create(model)).thenAnswer((_) async => model);
    when(() => dataSource.update(model)).thenAnswer((_) async => model);
    when(() => dataSource.existsByName('Manzana'))
        .thenAnswer((_) async => true);

    expect((await repository.create(product).run()).toNullable(), product);
    expect((await repository.update(product).run()).toNullable(), product);
    expect(
      (await repository.existsByName('Manzana').run()).toNullable(),
      isTrue,
    );
  });

  test('delete y uploadImage llaman al datasource', () async {
    final file = File('foto.jpg');
    when(() => dataSource.delete('p1')).thenAnswer((_) async {});
    when(() => dataSource.uploadImage(file, 'foto.jpg'))
        .thenAnswer((_) async => 'url');

    expect((await repository.delete('p1').run()).isRight(), isTrue);
    expect(
      (await repository.uploadImage(file, 'foto.jpg').run()).toNullable(),
      'url',
    );
  });

  group('getOffers', () {
    void stubOffers(List<String>? categoryIds) {
      when(
        () => dataSource.getOffers(
          branchId: 'b1',
          categoryIds: categoryIds,
        ),
      ).thenAnswer((_) async => [model]);
    }

    test('sin categoría trae todas', () async {
      stubOffers(null);

      final result = await repository.getOffers('b1').run();

      expect(result.toNullable()!.products, [product]);
      verifyNever(() => dataSource.getCategoryTreeIds(any()));
    });

    test('incluye las subcategorías', () async {
      when(() => dataSource.getCategoryTreeIds('cat1'))
          .thenAnswer((_) async => ['cat1', 'cat2']);
      stubOffers(['cat1', 'cat2']);

      final result =
          await repository.getOffers('b1', categoryId: 'cat1').run();

      expect(result.toNullable()!.categoryUnavailable, isFalse);
    });

    test('avisa si la categoría ya no está disponible', () async {
      when(() => dataSource.getCategoryTreeIds('cat1'))
          .thenAnswer((_) async => []);
      stubOffers(null);

      final result =
          await repository.getOffers('b1', categoryId: 'cat1').run();

      expect(result.toNullable()!.categoryUnavailable, isTrue);
    });
  });

  test('devuelve Left si el datasource falla', () async {
    when(dataSource.getAll).thenThrow(Exception('sin red'));

    expect((await repository.getAll().run()).isLeft(), isTrue);
  });
}
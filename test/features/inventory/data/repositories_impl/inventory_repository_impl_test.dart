import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/inventory/data/models/inventory_model.dart';
import 'package:fruti_express_jahr_admin/features/inventory/data/repositories_impl/inventory_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockInventoryRemoteDataSource dataSource;
  late InventoryRepositoryImpl repository;
  final inventory = buildInventory();
  final model = InventoryModelX.fromDomain(inventory);

  setUp(() {
    dataSource = MockInventoryRemoteDataSource();
    repository = InventoryRepositoryImpl(dataSource);
  });

  test('create devuelve la entidad', () async {
    when(() => dataSource.create(model)).thenAnswer((_) async => model);

    final result = await repository.create(inventory).run();

    expect(result.toNullable(), inventory);
  });

  test('update devuelve la entidad', () async {
    when(() => dataSource.update(model)).thenAnswer((_) async => model);

    final result = await repository.update(inventory).run();

    expect(result.toNullable(), inventory);
  });

  test('get devuelve null si no existe', () async {
    when(() => dataSource.get(productId: 'p1', branchId: 'b1'))
        .thenAnswer((_) async => null);

    final result =
        await repository.get(productId: 'p1', branchId: 'b1').run();

    expect(result.isRight(), isTrue);
    expect(result.toNullable(), isNull);
  });

  test('getByProduct y getByBranch devuelven entidades', () async {
    when(() => dataSource.getByProduct('p1'))
        .thenAnswer((_) async => [model]);
    when(() => dataSource.getByBranch('b1'))
        .thenAnswer((_) async => [model]);

    final byProduct = await repository.getByProduct('p1').run();
    final byBranch = await repository.getByBranch('b1').run();

    expect(byProduct.toNullable(), [inventory]);
    expect(byBranch.toNullable(), [inventory]);
  });

  test('adjustStockAtomically llama al datasource', () async {
    when(
      () => dataSource.adjustStockAtomically(
        productId: 'p1',
        branchId: 'b1',
        quantityChange: -2,
      ),
    ).thenAnswer((_) async {});

    final result = await repository
        .adjustStockAtomically(
          productId: 'p1',
          branchId: 'b1',
          quantityChange: -2,
        )
        .run();

    expect(result, right(unit));
  });

  test('getCurrentStock devuelve la cantidad', () async {
    when(() => dataSource.getCurrentStock('p1', 'b1'))
        .thenAnswer((_) async => 7);

    final result = await repository.getCurrentStock('p1', 'b1').run();

    expect(result.toNullable(), 7);
  });

  test('watchByBranch emite entidades', () async {
    when(() => dataSource.watchByBranch('b1'))
        .thenAnswer((_) => Stream.value([model]));

    final result = await repository.watchByBranch('b1').first;

    expect(result.toNullable(), [inventory]);
  });

  test('devuelve Left si el datasource falla', () async {
    when(() => dataSource.getByBranch('b1')).thenThrow(Exception('sin red'));

    final result = await repository.getByBranch('b1').run();

    expect(result.isLeft(), isTrue);
  });
}
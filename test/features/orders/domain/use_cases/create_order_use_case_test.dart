import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/repositories/order_repository.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/create_order_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/failure_helpers.dart';
import '../../../../helpers/fakes.dart';

class MockOrderRepository extends Mock implements OrderRepository {}

class MockInventoryRepository extends Mock implements InventoryRepository {}

void main() {
  late MockOrderRepository orders;
  late MockInventoryRepository inventory;
  late CreateOrderUseCase useCase;

  setUp(() {
    orders = MockOrderRepository();
    inventory = MockInventoryRepository();
    useCase = CreateOrderUseCase(orders, inventory);
  });

  test('con stock suficiente crea el pedido', () async {
    final params = buildCreateOrderParams();
    final created = buildOrder();
    when(() => inventory.getCurrentStock('p1', 'b1'))
        .thenReturn(TaskEither.right(10));
    when(() => orders.create(params)).thenReturn(TaskEither.right(created));

    final result = await useCase.execute(params).run();

    result.fold(
      (failure) => fail('No debía fallar: $failure'),
      (order) => expect(order, created),
    );
    verify(() => orders.create(params)).called(1);
  });

  test('pedir justo el stock disponible sí se permite', () async {
    final params = buildCreateOrderParams(items: [buildItem(quantity: 2)]);
    when(() => inventory.getCurrentStock('p1', 'b1'))
        .thenReturn(TaskEither.right(2));
    when(() => orders.create(params))
        .thenReturn(TaskEither.right(buildOrder()));

    final result = await useCase.execute(params).run();

    expect(result.isRight(), isTrue);
  });

  test('con stock insuficiente falla con el producto y no crea el pedido', () async {
    final params = buildCreateOrderParams(items: [buildItem(quantity: 2)]);
    when(() => inventory.getCurrentStock('p1', 'b1'))
        .thenReturn(TaskEither.right(1));

    final result = await useCase.execute(params).run();

    result.fold(
      (failure) {
        expect(codeOf(failure), FailureCode.insufficientStock);
        expect(paramsOf(failure), {
          'productName': 'Manzana',
          'stock': 1,
          'unit': 'piece',
        });
      },
      (_) => fail('Debía fallar'),
    );
    verifyNever(() => orders.create(params));
  });

  test('si el segundo producto no alcanza, avisa de ese producto', () async {
    final params = buildCreateOrderParams(items: [
      buildItem(productId: 'p1', name: 'Manzana'),
      buildItem(productId: 'p2', name: 'Pera', quantity: 5),
    ]);
    when(() => inventory.getCurrentStock('p1', 'b1'))
        .thenReturn(TaskEither.right(10));
    when(() => inventory.getCurrentStock('p2', 'b1'))
        .thenReturn(TaskEither.right(3));

    final result = await useCase.execute(params).run();

    result.fold(
      (failure) => expect(paramsOf(failure)?['productName'], 'Pera'),
      (_) => fail('Debía fallar'),
    );
    verifyNever(() => orders.create(params));
  });

  test('si falla la consulta de stock, devuelve ese fallo y no crea el pedido', () async {
    final params = buildCreateOrderParams();
    when(() => inventory.getCurrentStock('p1', 'b1')).thenReturn(
      TaskEither.left(const Failure.server(FailureCode.networkConnectionFailed)),
    );

    final result = await useCase.execute(params).run();

    result.fold(
      (failure) => expect(codeOf(failure), FailureCode.networkConnectionFailed),
      (_) => fail('Debía fallar'),
    );
    verifyNever(() => orders.create(params));
  });

  test('si el servidor rechaza la creación, devuelve su fallo', () async {
    final params = buildCreateOrderParams();
    when(() => inventory.getCurrentStock('p1', 'b1'))
        .thenReturn(TaskEither.right(10));
    when(() => orders.create(params)).thenReturn(
      TaskEither.left(const Failure.validation(FailureCode.branchNotAvailable)),
    );

    final result = await useCase.execute(params).run();

    result.fold(
      (failure) => expect(codeOf(failure), FailureCode.branchNotAvailable),
      (_) => fail('Debía fallar'),
    );
  });
}
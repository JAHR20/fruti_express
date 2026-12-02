import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/features/orders/data/datasources/order_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/orders/data/models/order_model.dart';
import 'package:fruti_express_jahr_admin/features/orders/data/repositories_impl/order_repository_impl.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../helpers/failure_helpers.dart';

class MockOrderRemoteDataSource extends Mock implements OrderRemoteDataSource {}

void main() {
  late MockOrderRemoteDataSource remote;
  late OrderRepositoryImpl repository;

  setUp(() {
    remote = MockOrderRemoteDataSource();
    repository = OrderRepositoryImpl(remote);
  });

  group('getById', () {
    test('un pedido que no existe es "registro no encontrado"', () async {
      when(() => remote.getById('o1')).thenAnswer((_) async => null);

      final result = await repository.getById('o1').run();

      result.fold(
        (failure) =>
            expect(codeOf(failure), FailureCode.databaseRecordNotFound),
        (_) => fail('Debía fallar'),
      );
    });
  });

  group('getByUser', () {
    test('sin pedidos devuelve una lista vacía', () async {
      when(() => remote.getByUser('c1')).thenAnswer((_) async => []);

      final result = await repository.getByUser('c1').run();

      result.fold(
        (failure) => fail('No debía fallar: $failure'),
        (orders) => expect(orders, isEmpty),
      );
    });

    test('un error de red se convierte en fallo', () async {
      when(
        () => remote.getByUser('c1'),
      ).thenThrow(Exception('SocketException: sin red'));

      final result = await repository.getByUser('c1').run();

      result.fold(
        (failure) =>
            expect(codeOf(failure), FailureCode.networkConnectionFailed),
        (_) => fail('Debía fallar'),
      );
    });
  });

  group('métricas', () {
    test('countByStatus manda el nombre del estado', () async {
      when(
        () => remote.countByStatus('b1', 'pendingPayment'),
      ).thenAnswer((_) async => 4);

      final result = await repository
          .countByStatus('b1', OrderStatus.pendingPayment)
          .run();

      expect(result.getOrElse((_) => -1), 4);
    });

    test('getTodaysSales devuelve el total de ventas', () async {
      when(() => remote.getTodaysSales('b1')).thenAnswer((_) async => 125000);

      final result = await repository.getTodaysSales('b1').run();

      expect(result.getOrElse((_) => -1), 125000);
    });

    test('countTodaysOrders devuelve la cantidad', () async {
      when(() => remote.countTodaysOrders('b1')).thenAnswer((_) async => 7);

      final result = await repository.countTodaysOrders('b1').run();

      expect(result.getOrElse((_) => -1), 7);
    });
  });

  group('operaciones del encargado', () {
    test('asignar repartidor termina bien', () async {
      when(
        () => remote.assignDriverAndPrepare(orderId: 'o1', driverId: 'd1'),
      ).thenAnswer((_) async {});

      final result = await repository
          .assignDriverAndPrepare(orderId: 'o1', driverId: 'd1')
          .run();

      expect(result.isRight(), isTrue);
    });

    test(
      'asignar repartidor a un pedido sin confirmar da orderNotConfirmed',
      () async {
        when(
          () => remote.assignDriverAndPrepare(orderId: 'o1', driverId: 'd1'),
        ).thenThrow(
          PostgrestException(
            message: 'El pedido debe estar confirmado',
            code: 'P0001',
          ),
        );

        final result = await repository
            .assignDriverAndPrepare(orderId: 'o1', driverId: 'd1')
            .run();

        result.fold(
          (failure) => expect(codeOf(failure), FailureCode.orderNotConfirmed),
          (_) => fail('Debía fallar'),
        );
      },
    );

    test('confirmar un pedido en efectivo termina bien', () async {
      when(
        () => remote.confirmCashOrder(orderId: 'o1'),
      ).thenAnswer((_) async {});

      final result = await repository.confirmCashOrder(orderId: 'o1').run();

      expect(result.isRight(), isTrue);
    });

    test(
      'confirmar un pedido que ya no está pendiente da orderNotPending',
      () async {
        when(() => remote.confirmCashOrder(orderId: 'o1')).thenThrow(
          PostgrestException(
            message: 'El pedido no está pendiente de confirmación',
            code: 'P0001',
          ),
        );

        final result = await repository.confirmCashOrder(orderId: 'o1').run();

        result.fold(
          (failure) => expect(codeOf(failure), FailureCode.orderNotPending),
          (_) => fail('Debía fallar'),
        );
      },
    );
  });

  group('flujos en tiempo real', () {
    test('watchByBranch emite los pedidos', () async {
      when(
        () => remote.watchByBranch('b1'),
      ).thenAnswer((_) => Stream.value(<OrderModel>[]));

      final events = await repository.watchByBranch('b1').toList();

      expect(events, hasLength(1));
      expect(events.first.isRight(), isTrue);
    });

    test('watchByBranch emite un fallo cuando el stream falla', () async {
      when(
        () => remote.watchByBranch('b1'),
      ).thenAnswer((_) => Stream<List<OrderModel>>.error(Exception('boom')));

      final events = await repository.watchByBranch('b1').toList();

      expect(events, hasLength(1));
      expect(events.first.isLeft(), isTrue);
    });

    test('watchByDriver emite un fallo cuando el stream falla', () async {
      when(
        () => remote.watchByDriver('d1'),
      ).thenAnswer((_) => Stream<List<OrderModel>>.error(Exception('boom')));

      final events = await repository.watchByDriver('d1').toList();

      expect(events, hasLength(1));
      expect(events.first.isLeft(), isTrue);
    });
  });
}

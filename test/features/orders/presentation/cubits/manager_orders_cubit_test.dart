import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/cancellation_reason.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/assign_driver_and_prepare_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/cancel_cash_order_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/confirm_cash_order_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/watch_branch_orders_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/manager_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/manager_orders_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

class MockWatchBranchOrders extends Mock implements WatchBranchOrdersUseCase {}

class MockConfirmCashOrder extends Mock implements ConfirmCashOrderUseCase {}

class MockCancelCashOrder extends Mock implements CancelCashOrderUseCase {}

class MockAssignDriver extends Mock implements AssignDriverAndPrepareUseCase {}

typedef OrdersEvent = Either<Failure, List<Order>>;

void main() {
  late MockWatchBranchOrders watchOrders;
  late MockConfirmCashOrder confirmOrder;
  late MockAssignDriver assignDriver;
  late StreamController<OrdersEvent> stream;
  late ManagerOrdersCubit cubit;
  late List<ManagerOrdersState> states;
  late StreamSubscription<ManagerOrdersState> statesSubscription;
  late MockCancelCashOrder cancelOrder;

  final orders = [buildOrder()];
  const offline = Failure.server(FailureCode.networkConnectionFailed);
  const offlineMessage = 'No hay conexión a internet. Revisa tu red.';

  setUp(() {
    watchOrders = MockWatchBranchOrders();
    confirmOrder = MockConfirmCashOrder();
    assignDriver = MockAssignDriver();
    stream = StreamController<OrdersEvent>.broadcast();
    when(() => watchOrders.execute('b1')).thenAnswer((_) => stream.stream);
    cancelOrder = MockCancelCashOrder();

    cubit = ManagerOrdersCubit(
      watchBranchOrdersUseCase: watchOrders,
      confirmCashOrderUseCase: confirmOrder,
      cancelCashOrderUseCase: cancelOrder,
      assignDriverAndPrepareUseCase: assignDriver,
    );
    states = [];
    statesSubscription = cubit.stream.listen(states.add);
  });

  tearDown(() async {
    await statesSubscription.cancel();
    await cubit.close();
    await stream.close();
  });

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  /// Empieza a observar la sucursal b1 y entrega los primeros pedidos.
  Future<void> startWithOrders() async {
    cubit.startWatching('b1');
    stream.add(Right(orders));
    await flush();
    states.clear();
  }

  group('observar pedidos', () {
    test('empieza cargando y luego muestra los pedidos', () async {
      cubit.startWatching('b1');
      stream.add(Right(orders));
      await flush();

      expect(states.map((s) => s.status), [
        ManagerOrdersStatus.loading,
        ManagerOrdersStatus.ready,
      ]);
      expect(cubit.state.orders, orders);
    });

    test('un error antes de tener datos es un fallo con mensaje', () async {
      cubit.startWatching('b1');
      stream.add(Left(offline));
      await flush();

      expect(cubit.state.status, ManagerOrdersStatus.failure);
      expect(cubit.state.errorMessage, offlineMessage);
    });

    test('un error con datos conserva la lista y solo avisa', () async {
      await startWithOrders();

      stream.add(Left(offline));
      await flush();

      expect(cubit.state.status, ManagerOrdersStatus.ready);
      expect(cubit.state.orders, orders);
      expect(cubit.state.errorMessage, offlineMessage);
    });

    test('al llegar datos nuevos desaparece el aviso', () async {
      await startWithOrders();
      stream.add(Left(offline));
      await flush();

      stream.add(Right(orders));
      await flush();

      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.orders, orders);
    });

    test('volver a observar la misma sucursal no vacía la lista', () async {
      await startWithOrders();

      cubit.startWatching('b1');
      await flush();

      expect(
        states.map((s) => s.status),
        isNot(contains(ManagerOrdersStatus.loading)),
      );
      expect(cubit.state.orders, orders);
    });

    test(
      'cambiar de sucursal muestra el cargando y no deja pedidos de la anterior',
      () async {
        final other = StreamController<OrdersEvent>.broadcast();
        when(() => watchOrders.execute('b2')).thenAnswer((_) => other.stream);
        await startWithOrders();

        cubit.startWatching('b2');
        await flush();

        expect(cubit.state.status, ManagerOrdersStatus.loading);
        expect(cubit.state.orders, isEmpty);
        await other.close();
      },
    );

    test(
      'al dejar de observar, los datos nuevos ya no cambian el estado',
      () async {
        await startWithOrders();

        cubit.stopWatching();
        stream.add(Right([buildOrder(id: 'o2')]));
        await flush();

        expect(states, isEmpty);
        expect(cubit.state.orders, orders);
      },
    );
  });

  group('acciones del encargado', () {
    test(
      'confirmar un pedido marca el pedido en curso y lo libera al terminar',
      () async {
        when(
          () => confirmOrder.execute(orderId: 'o1'),
        ).thenReturn(TaskEither.right(unit));
        await startWithOrders();

        await cubit.confirmOrder('o1');
        await flush();

        expect(states.map((s) => s.processingOrderId), ['o1', null]);
        expect(cubit.state.orders, orders);
        expect(cubit.state.errorMessage, isNull);
      },
    );

    test(
      'si el servidor rechaza la confirmación, la lista se queda y se avisa',
      () async {
        when(() => confirmOrder.execute(orderId: 'o1')).thenReturn(
          TaskEither.left(
            const Failure.validation(FailureCode.orderNotPending),
          ),
        );
        await startWithOrders();

        await cubit.confirmOrder('o1');
        await flush();

        expect(cubit.state.status, ManagerOrdersStatus.ready);
        expect(cubit.state.orders, orders);
        expect(cubit.state.processingOrderId, isNull);
        expect(
          cubit.state.errorMessage,
          'Este pedido ya no está pendiente de confirmación.',
        );
      },
    );

    test(
      'asignar repartidor llama al caso de uso con el pedido y el repartidor',
      () async {
        when(
          () => assignDriver.execute(orderId: 'o1', driverId: 'd1'),
        ).thenReturn(TaskEither.right(unit));
        await startWithOrders();

        await cubit.assignDriverAndPrepare(orderId: 'o1', driverId: 'd1');

        verify(
          () => assignDriver.execute(orderId: 'o1', driverId: 'd1'),
        ).called(1);
      },
    );

    test('sin pedidos cargados no ejecuta ninguna acción', () async {
      await cubit.confirmOrder('o1');

      verifyNever(() => confirmOrder.execute(orderId: 'o1'));
    });

    test('mientras hay una acción en curso, ignora otra', () async {
      final completer = Completer<Either<Failure, Unit>>();
      when(
        () => confirmOrder.execute(orderId: 'o1'),
      ).thenReturn(TaskEither(() => completer.future));
      await startWithOrders();

      final first = cubit.confirmOrder('o1');
      final second = cubit.assignDriverAndPrepare(
        orderId: 'o2',
        driverId: 'd1',
      );

      completer.complete(Right<Failure, Unit>(unit));
      await first;
      await second;

      verifyNever(() => assignDriver.execute(orderId: 'o2', driverId: 'd1'));
    });

    test(
      'cancelar un pedido llama al caso de uso con el motivo y la nota',
      () async {
        when(
          () => cancelOrder.execute(
            orderId: 'o1',
            reason: CancellationReason.outOfStock,
            note: 'sin manzanas',
          ),
        ).thenReturn(TaskEither.right(unit));
        await startWithOrders();

        await cubit.cancelOrder(
          orderId: 'o1',
          reason: CancellationReason.outOfStock,
          note: 'sin manzanas',
        );

        verify(
          () => cancelOrder.execute(
            orderId: 'o1',
            reason: CancellationReason.outOfStock,
            note: 'sin manzanas',
          ),
        ).called(1);
      },
    );
  });
}

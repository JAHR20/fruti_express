import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/repositories/order_repository.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/manager_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/manager_orders_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

class MockOrderRepository extends Mock implements OrderRepository {}

void main() {
  late MockOrderRepository repository;
  late StreamController<Either<Failure, List<Order>>> stream;
  late ManagerOrdersCubit cubit;
  late List<ManagerOrdersState> states;
  late StreamSubscription<ManagerOrdersState> statesSubscription;

  final orders = [buildOrder()];

  setUp(() {
    repository = MockOrderRepository();
    stream = StreamController<Either<Failure, List<Order>>>.broadcast();
    when(() => repository.watchByBranch('b1')).thenAnswer((_) => stream.stream);

    cubit = ManagerOrdersCubit(repository: repository);
    states = [];
    statesSubscription = cubit.stream.listen(states.add);
  });

  tearDown(() async {
    await statesSubscription.cancel();
    await cubit.close();
    await stream.close();
  });

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  group('startWatching', () {
    test('empieza cargando y muestra los pedidos cuando llegan', () async {
      cubit.startWatching('b1');
      stream.add(Right(orders));
      await flush();

      expect(states, [
        const ManagerOrdersState.loading(),
        ManagerOrdersState.loaded(orders),
      ]);
    });

    test('un error del stream se muestra traducido', () async {
      cubit.startWatching('b1');
      stream.add(
        Left(const Failure.server(FailureCode.networkConnectionFailed)),
      );
      await flush();

      expect(
        states.last,
        const ManagerOrdersState.error(
          'No hay conexión a internet. Revisa tu red.',
        ),
      );
    });

    test('después de un error se recupera con el siguiente dato', () async {
      cubit.startWatching('b1');
      stream.add(
        Left(const Failure.server(FailureCode.networkConnectionFailed)),
      );
      stream.add(Right(orders));
      await flush();

      expect(states.last, ManagerOrdersState.loaded(orders));
    });

    test(
      'al dejar de observar, los datos nuevos ya no cambian el estado',
      () async {
        cubit.startWatching('b1');
        stream.add(Right(orders));
        await flush();
        final before = states.length;

        cubit.stopWatching();
        stream.add(Right(orders));
        await flush();

        expect(states.length, before);
      },
    );
  });

  group('confirmOrder', () {
    test('sin pedidos cargados no hace nada', () async {
      await cubit.confirmOrder('o1');
      await flush();

      verifyNever(() => repository.confirmCashOrder(orderId: 'o1'));
    });

    test('con pedidos cargados confirma y vuelve a mostrar la lista', () async {
      when(
        () => repository.confirmCashOrder(orderId: 'o1'),
      ).thenReturn(TaskEither.right(unit));
      cubit.startWatching('b1');
      stream.add(Right(orders));
      await flush();
      states.clear();

      await cubit.confirmOrder('o1');
      await flush();

      expect(states, [
        ManagerOrdersState.performingAction(orders: orders, orderId: 'o1'),
        ManagerOrdersState.loaded(orders),
      ]);
    });

    test('si el servidor rechaza la confirmación, muestra el error', () async {
      when(() => repository.confirmCashOrder(orderId: 'o1')).thenReturn(
        TaskEither.left(const Failure.validation(FailureCode.orderNotPending)),
      );
      cubit.startWatching('b1');
      stream.add(Right(orders));
      await flush();
      states.clear();

      await cubit.confirmOrder('o1');
      await flush();

      expect(
        states.last,
        const ManagerOrdersState.error(
          'Este pedido ya no está pendiente de confirmación.',
        ),
      );
    });
  });
}

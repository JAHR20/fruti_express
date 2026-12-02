import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/delivery_failure_reason.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/confirm_delivery_params.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/confirm_delivery_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/depart_for_delivery_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/fail_delivery_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/upload_delivery_evidence_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/watch_driver_orders_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/driver_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/driver_orders_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

class MockWatchDriverOrders extends Mock implements WatchDriverOrdersUseCase {}

class MockDepart extends Mock implements DepartForDeliveryUseCase {}

class MockConfirmDelivery extends Mock implements ConfirmDeliveryUseCase {}

class MockUploadEvidence extends Mock
    implements UploadDeliveryEvidenceUseCase {}

class MockFailDelivery extends Mock implements FailDeliveryUseCase {}

typedef OrdersEvent = Either<Failure, List<Order>>;

void main() {
  late MockWatchDriverOrders watchOrders;
  late MockDepart depart;
  late MockConfirmDelivery confirmDelivery;
  late MockUploadEvidence uploadEvidence;
  late StreamController<OrdersEvent> stream;
  late DriverOrdersCubit cubit;
  late List<DriverOrdersState> states;
  late StreamSubscription<DriverOrdersState> statesSubscription;
  late MockFailDelivery failDelivery;

  final orders = [buildOrder()];
  const offline = Failure.server(FailureCode.networkConnectionFailed);
  const offlineMessage = 'No hay conexión a internet. Revisa tu red.';

  setUpAll(() {
    registerFallbackValue(
      ConfirmDeliveryParams(
        orderId: 'fallback',
        confirmationCode: null,
        evidenceUrl: null,
      ),
    );
  });

  setUp(() {
    watchOrders = MockWatchDriverOrders();
    depart = MockDepart();
    confirmDelivery = MockConfirmDelivery();
    uploadEvidence = MockUploadEvidence();
    stream = StreamController<OrdersEvent>.broadcast();
    failDelivery = MockFailDelivery();
    when(() => watchOrders.execute('d1')).thenAnswer((_) => stream.stream);

    cubit = DriverOrdersCubit(
      watchOrdersUseCase: watchOrders,
      departForDeliveryUseCase: depart,
      confirmDeliveryUseCase: confirmDelivery,
      uploadEvidenceUseCase: uploadEvidence,
      failDeliveryUseCase: failDelivery,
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

  Future<void> startWithOrders() async {
    cubit.startWatching('d1');
    stream.add(Right(orders));
    await flush();
    states.clear();
  }

  group('observar pedidos', () {
    test('empieza cargando y luego muestra los pedidos', () async {
      cubit.startWatching('d1');
      stream.add(Right(orders));
      await flush();

      expect(states.map((s) => s.status), [
        DriverOrdersStatus.loading,
        DriverOrdersStatus.ready,
      ]);
      expect(cubit.state.orders, orders);
    });

    test('un error antes de tener datos es un fallo con mensaje', () async {
      cubit.startWatching('d1');
      stream.add(Left(offline));
      await flush();

      expect(cubit.state.status, DriverOrdersStatus.failure);
      expect(cubit.state.errorMessage, offlineMessage);
    });

    test('un error con datos conserva la lista y solo avisa', () async {
      await startWithOrders();

      stream.add(Left(offline));
      await flush();

      expect(cubit.state.status, DriverOrdersStatus.ready);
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
    });
  });

  group('salir a ruta', () {
    test('reemplaza el pedido actualizado en la lista', () async {
      final updated = buildOrder().copyWith(status: OrderStatus.onTheWay);
      when(() => depart.execute('o1')).thenReturn(TaskEither.right(updated));
      await startWithOrders();

      await cubit.departForDelivery('o1');
      await flush();

      expect(cubit.state.orders.single.status, OrderStatus.onTheWay);
      expect(cubit.state.processingOrderId, isNull);
    });

    test('si falla, la lista se queda y se avisa', () async {
      when(() => depart.execute('o1')).thenReturn(
        TaskEither.left(
          const Failure.validation(FailureCode.orderNotReadyToDepart),
        ),
      );
      await startWithOrders();

      await cubit.departForDelivery('o1');
      await flush();

      expect(cubit.state.orders, orders);
      expect(cubit.state.processingOrderId, isNull);
      expect(
        cubit.state.errorMessage,
        'Este pedido todavía no está listo para salir a ruta.',
      );
    });

    test('un segundo toque mientras se procesa no repite la acción', () async {
      final completer = Completer<Either<Failure, Order>>();
      when(
        () => depart.execute('o1'),
      ).thenReturn(TaskEither(() => completer.future));
      await startWithOrders();

      final first = cubit.departForDelivery('o1');
      final second = cubit.departForDelivery('o1');

      completer.complete(Right<Failure, Order>(buildOrder()));
      await first;
      await second;

      verify(() => depart.execute('o1')).called(1);
    });
  });

  group('confirmar entrega', () {
    test(
      'con foto: sube la evidencia y la manda con la confirmación',
      () async {
        when(
          () => uploadEvidence.execute(photoPath: '/foto.jpg', orderId: 'o1'),
        ).thenReturn(TaskEither.right('https://img/o1.jpg'));
        when(
          () => confirmDelivery.execute(any()),
        ).thenReturn(TaskEither.right(unit));
        await startWithOrders();

        await cubit.confirmDelivery(orderId: 'o1', photoPath: '/foto.jpg');

        final params =
            verify(() => confirmDelivery.execute(captureAny())).captured.single
                as ConfirmDeliveryParams;
        expect(params.orderId, 'o1');
        expect(params.evidenceUrl, 'https://img/o1.jpg');
        expect(params.confirmationCode, isNull);
      },
    );

    test('con código y sin foto: no sube nada', () async {
      when(
        () => confirmDelivery.execute(any()),
      ).thenReturn(TaskEither.right(unit));
      await startWithOrders();

      await cubit.confirmDelivery(orderId: 'o1', confirmationCode: '1234');

      verifyNever(
        () => uploadEvidence.execute(
          photoPath: any(named: 'photoPath'),
          orderId: any(named: 'orderId'),
        ),
      );
      final params =
          verify(() => confirmDelivery.execute(captureAny())).captured.single
              as ConfirmDeliveryParams;
      expect(params.confirmationCode, '1234');
      expect(params.evidenceUrl, isNull);
    });

    test('si falla la subida de la foto, no confirma y avisa', () async {
      when(
        () => uploadEvidence.execute(photoPath: '/foto.jpg', orderId: 'o1'),
      ).thenReturn(TaskEither.left(offline));
      await startWithOrders();

      await cubit.confirmDelivery(orderId: 'o1', photoPath: '/foto.jpg');
      await flush();

      verifyNever(() => confirmDelivery.execute(any()));
      expect(cubit.state.orders, orders);
      expect(cubit.state.processingOrderId, isNull);
      expect(cubit.state.errorMessage, offlineMessage);
    });

    test('si el servidor rechaza la confirmación, la lista se queda', () async {
      when(() => confirmDelivery.execute(any())).thenReturn(
        TaskEither.left(
          const Failure.validation(FailureCode.incorrectDeliveryCode),
        ),
      );
      await startWithOrders();

      await cubit.confirmDelivery(orderId: 'o1', confirmationCode: '0000');
      await flush();

      expect(cubit.state.orders, orders);
      expect(
        cubit.state.errorMessage,
        'Código incorrecto. Verifica con el cliente e intenta de nuevo.',
      );
    });

    test('sin pedidos cargados no ejecuta ninguna acción', () async {
      await cubit.confirmDelivery(orderId: 'o1', confirmationCode: '1234');

      verifyNever(() => confirmDelivery.execute(any()));
    });
  });

  group('entrega fallida', () {
    test('llama al caso de uso con el motivo y la nota', () async {
      when(
        () => failDelivery.execute(
          orderId: 'o1',
          reason: DeliveryFailureReason.customerAbsent,
          note: 'no abrió la puerta',
        ),
      ).thenReturn(TaskEither.right(unit));
      await startWithOrders();

      await cubit.failDelivery(
        orderId: 'o1',
        reason: DeliveryFailureReason.customerAbsent,
        note: 'no abrió la puerta',
      );
      await flush();

      verify(
        () => failDelivery.execute(
          orderId: 'o1',
          reason: DeliveryFailureReason.customerAbsent,
          note: 'no abrió la puerta',
        ),
      ).called(1);
      expect(cubit.state.processingOrderId, isNull);
      expect(cubit.state.errorMessage, isNull);
    });

    test('si el servidor lo rechaza, la lista se queda y se avisa', () async {
      when(
        () => failDelivery.execute(
          orderId: 'o1',
          reason: DeliveryFailureReason.wrongAddress,
          note: null,
        ),
      ).thenReturn(
        TaskEither.left(
          const Failure.validation(FailureCode.invalidFailureReason),
        ),
      );
      await startWithOrders();

      await cubit.failDelivery(
        orderId: 'o1',
        reason: DeliveryFailureReason.wrongAddress,
      );
      await flush();

      expect(cubit.state.orders, orders);
      expect(cubit.state.processingOrderId, isNull);
      expect(cubit.state.errorMessage, 'El motivo elegido no es válido.');
    });
  });
}

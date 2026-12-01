import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/payments/domain/entities/card_payment_result.dart';
import 'package:fruti_express_jahr_admin/features/payments/domain/use_cases/cancel_unpaid_order_use_case.dart';
import 'package:fruti_express_jahr_admin/features/payments/domain/use_cases/create_card_payment_use_case.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/cubits/card_payment_cubit.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/cubits/card_payment_state.dart';
import 'package:mocktail/mocktail.dart';

class MockCreateCardPayment extends Mock implements CreateCardPaymentUseCase {}

class MockCancelUnpaidOrder extends Mock implements CancelUnpaidOrderUseCase {}

void main() {
  late MockCreateCardPayment createPayment;
  late MockCancelUnpaidOrder cancelOrder;
  late CardPaymentCubit cubit;

  setUp(() {
    createPayment = MockCreateCardPayment();
    cancelOrder = MockCancelUnpaidOrder();
    cubit = CardPaymentCubit(
      createCardPaymentUseCase: createPayment,
      cancelUnpaidOrderUseCase: cancelOrder,
    );
  });

  tearDown(() => cubit.close());

  Future<void> pay() => cubit.pay(
    orderId: 'o1',
    token: 'tok',
    paymentMethodId: 'visa',
    paymentTypeId: 'credit_card',
  );

  void stubPayment(TaskEither<Failure, CardPaymentResult> response) {
    when(() => createPayment.execute(
          orderId: 'o1',
          token: 'tok',
          paymentMethodId: 'visa',
          paymentTypeId: 'credit_card',
          installments: 1,
        )).thenReturn(response);
  }

  /// Ejecuta el pago y devuelve todos los estados que emitió el cubit.
  Future<List<CardPaymentState>> payAndCollect(
    TaskEither<Failure, CardPaymentResult> response,
  ) async {
    stubPayment(response);
    final states = <CardPaymentState>[];
    final subscription = cubit.stream.listen(states.add);

    await pay();
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    return states;
  }

  group('pay', () {
    test('un pago aprobado pasa por processing y termina en approved', () async {
      final states = await payAndCollect(
        TaskEither.right(const CardPaymentResult(
          status: CardPaymentStatus.approved,
          orderId: 'o1',
        )),
      );

      expect(states, [
        const CardPaymentState.processing(),
        const CardPaymentState.approved('o1'),
      ]);
    });

    test('un pago rechazado muestra el mensaje del servidor', () async {
      final states = await payAndCollect(
        TaskEither.right(const CardPaymentResult(
          status: CardPaymentStatus.rejected,
          orderId: 'o1',
          message: 'Tu banco rechazó el pago.',
        )),
      );

      expect(states, [
        const CardPaymentState.processing(),
        const CardPaymentState.rejected('Tu banco rechazó el pago.'),
      ]);
    });

    test('un rechazo sin mensaje usa uno por defecto', () async {
      final states = await payAndCollect(
        TaskEither.right(const CardPaymentResult(
          status: CardPaymentStatus.rejected,
          orderId: 'o1',
        )),
      );

      expect(states, [
        const CardPaymentState.processing(),
        const CardPaymentState.rejected('El pago no se pudo completar.'),
      ]);
    });

    test('un pago pendiente lleva el id del pedido', () async {
      final states = await payAndCollect(
        TaskEither.right(const CardPaymentResult(
          status: CardPaymentStatus.pending,
          orderId: 'o1',
        )),
      );

      expect(states, [
        const CardPaymentState.processing(),
        const CardPaymentState.pending('o1'),
      ]);
    });

    test('un fallo se traduce a un mensaje para el usuario', () async {
      final states = await payAndCollect(
        TaskEither.left(
          const Failure.server(FailureCode.networkConnectionFailed),
        ),
      );

      expect(states, [
        const CardPaymentState.processing(),
        const CardPaymentState.error('No hay conexión a internet. Revisa tu red.'),
      ]);
    });

    test('un segundo toque mientras se cobra no genera otro cobro', () async {
      final completer = Completer<Either<Failure, CardPaymentResult>>();
      stubPayment(TaskEither(() => completer.future));

      final first = pay();
      final second = pay(); // el usuario toca otra vez

      completer.complete(
        Right<Failure, CardPaymentResult>(const CardPaymentResult(
          status: CardPaymentStatus.approved,
          orderId: 'o1',
        )),
      );
      await first;
      await second;

      verify(() => createPayment.execute(
            orderId: 'o1',
            token: 'tok',
            paymentMethodId: 'visa',
            paymentTypeId: 'credit_card',
            installments: 1,
          )).called(1);
    });
  });

  group('abandon', () {
    test('cancela el pedido sin pagar', () async {
      when(() => cancelOrder.execute(orderId: 'o1'))
          .thenReturn(TaskEither.right(null));

      await cubit.abandon('o1');

      verify(() => cancelOrder.execute(orderId: 'o1')).called(1);
    });
  });
}
import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/order_refund.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/refund_result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_reason.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_status.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/use_cases/get_order_refunds_use_case.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/use_cases/request_refund_use_case.dart';
import 'package:fruti_express_jahr_admin/features/refunds/presentation/cubits/refund_cubit.dart';
import 'package:mocktail/mocktail.dart';

class MockRequestRefund extends Mock implements RequestRefundUseCase {}

class MockGetOrderRefunds extends Mock implements GetOrderRefundsUseCase {}

void main() {
  late MockRequestRefund requestRefund;
  late MockGetOrderRefunds getRefunds;
  late RefundCubit cubit;

  final refund = OrderRefund(
    id: 'r1',
    orderId: 'o1',
    amount: 1000,
    reason: RefundReason.damagedProduct,
    status: RefundStatus.approved,
    createdAt: DateTime.utc(2026, 11, 29),
  );

  setUp(() {
    requestRefund = MockRequestRefund();
    getRefunds = MockGetOrderRefunds();
    cubit = RefundCubit(
      requestRefundUseCase: requestRefund,
      getOrderRefundsUseCase: getRefunds,
    );
  });

  tearDown(() => cubit.close());

  void stubHistory(TaskEither<Failure, List<OrderRefund>> response) {
    when(() => getRefunds.execute(orderId: 'o1')).thenReturn(response);
  }

  void stubRequest(TaskEither<Failure, RefundResult> response) {
    when(() => requestRefund.execute(
          orderId: 'o1',
          amount: 1000,
          reason: RefundReason.damagedProduct,
          note: null,
        )).thenReturn(response);
  }

  Future<void> submit() => cubit.submit(
    orderId: 'o1',
    amount: 1000,
    reason: RefundReason.damagedProduct,
  );

  group('load', () {
    test('muestra el cargando y luego el historial', () async {
      stubHistory(TaskEither.right([refund]));
      final states = <bool>[];
      final subscription = cubit.stream.listen((s) => states.add(s.isLoading));

      await cubit.load('o1');
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      expect(states, [true, false]);
      expect(cubit.state.refunds, [refund]);
      expect(cubit.state.errorMessage, isNull);
    });

    test('un fallo deja un mensaje y apaga el cargando', () async {
      stubHistory(TaskEither.left(
        const Failure.server(FailureCode.networkConnectionFailed),
      ));

      await cubit.load('o1');

      expect(cubit.state.isLoading, isFalse);
      expect(
        cubit.state.errorMessage,
        'No hay conexión a internet. Revisa tu red.',
      );
    });
  });

  group('submit', () {
    test('un reembolso aprobado guarda el resultado y recarga el historial', () async {
      stubRequest(TaskEither.right(const RefundResult(
        refundId: 'r1',
        outcome: RefundOutcome.approved,
      )));
      stubHistory(TaskEither.right([refund]));

      await submit();

      expect(cubit.state.isSubmitting, isFalse);
      expect(cubit.state.lastResult?.outcome, RefundOutcome.approved);
      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.refunds, [refund]);
      verify(() => getRefunds.execute(orderId: 'o1')).called(1);
    });

    test('un reembolso pendiente se informa como pendiente', () async {
      stubRequest(TaskEither.right(const RefundResult(
        refundId: 'r1',
        outcome: RefundOutcome.pending,
      )));
      stubHistory(TaskEither.right([refund]));

      await submit();

      expect(cubit.state.lastResult?.outcome, RefundOutcome.pending);
    });

       test('un fallo informa el mensaje, no deja resultado y recarga el historial', () async {
      stubRequest(TaskEither.left(
        const Failure.server(FailureCode.networkConnectionFailed),
      ));
      stubHistory(TaskEither.right([refund]));
      final messages = <String?>[];
      final subscription = cubit.stream.listen(
        (state) => messages.add(state.errorMessage),
      );

      await submit();
      await Future<void>.delayed(Duration.zero);
      await subscription.cancel();

      // La pantalla escucha esta emisión para mostrar el aviso.
      expect(messages, contains('No hay conexión a internet. Revisa tu red.'));
      expect(cubit.state.isSubmitting, isFalse);
      expect(cubit.state.lastResult, isNull);
      verify(() => getRefunds.execute(orderId: 'o1')).called(1);
    });

    test('un segundo toque mientras se procesa no pide otro reembolso', () async {
      final completer = Completer<Either<Failure, RefundResult>>();
      stubRequest(TaskEither(() => completer.future));
      stubHistory(TaskEither.right([refund]));

      final first = submit();
      final second = submit(); // el admin toca otra vez

      completer.complete(
        Right<Failure, RefundResult>(const RefundResult(
          refundId: 'r1',
          outcome: RefundOutcome.approved,
        )),
      );
      await first;
      await second;

      verify(() => requestRefund.execute(
            orderId: 'o1',
            amount: 1000,
            reason: RefundReason.damagedProduct,
            note: null,
          )).called(1);
    });
  });
}
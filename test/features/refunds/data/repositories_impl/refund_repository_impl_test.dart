import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/datasources/refund_remote_data_source.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/models/order_refund_model.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/models/refund_result_model.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/repositories_impl/refund_repository_impl.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/refund_result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_reason.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/failure_helpers.dart';

class MockRefundRemoteDataSource extends Mock
    implements RefundRemoteDataSource {}

OrderRefundModel modelWith({String status = 'approved'}) => OrderRefundModel(
  id: 'r1',
  orderId: 'o1',
  amount: 1000,
  reason: 'other',
  status: status,
  createdAt: DateTime.utc(2026, 11, 29),
);

void main() {
  late MockRefundRemoteDataSource remote;
  late RefundRepositoryImpl repository;

  setUp(() {
    remote = MockRefundRemoteDataSource();
    repository = RefundRepositoryImpl(remote);
  });

  group('requestRefund', () {
    test('manda el motivo como texto y devuelve el resultado', () async {
      when(() => remote.requestRefund(
            orderId: 'o1',
            amount: 1000,
            reason: 'damaged_product',
            note: 'caja rota',
          )).thenAnswer(
        (_) async => const RefundResultModel(
          result: 'approved',
          refundId: 'r1',
        ),
      );

      final result = await repository
          .requestRefund(
            orderId: 'o1',
            amount: 1000,
            reason: RefundReason.damagedProduct,
            note: 'caja rota',
          )
          .run();

      result.fold(
        (failure) => fail('No debía fallar: $failure'),
        (value) {
          expect(value.outcome, RefundOutcome.approved);
          expect(value.refundId, 'r1');
        },
      );
    });

    test('convierte una excepción en un fallo', () async {
      when(() => remote.requestRefund(
            orderId: 'o1',
            amount: 1000,
            reason: 'other',
            note: null,
          )).thenThrow(Exception('El reembolso supera lo cobrado en el pedido.'));

      final result = await repository
          .requestRefund(
            orderId: 'o1',
            amount: 1000,
            reason: RefundReason.other,
          )
          .run();

      result.fold(
        (failure) => expect(codeOf(failure), FailureCode.genericError),
        (_) => fail('Debía fallar'),
      );
    });
  });

  group('getByOrder', () {
    test('convierte los modelos a entidades', () async {
      when(() => remote.getByOrder('o1'))
          .thenAnswer((_) async => [modelWith(), modelWith()]);

      final result = await repository.getByOrder('o1').run();

      result.fold(
        (failure) => fail('No debía fallar: $failure'),
        (refunds) => expect(refunds, hasLength(2)),
      );
    });

    test('un estado desconocido de la base es un fallo, no un cierre de la app', () async {
      when(() => remote.getByOrder('o1'))
          .thenAnswer((_) async => [modelWith(status: 'raro')]);

      final result = await repository.getByOrder('o1').run();

      expect(result.isLeft(), isTrue);
    });
  });
}
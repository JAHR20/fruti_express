import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/models/order_refund_model.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/models/refund_result_model.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/refund_result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_reason.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_status.dart';

void main() {
  group('OrderRefundModel', () {
    test('convierte una fila de order_refunds a la entidad', () {
      final refund = OrderRefundModel.fromJson({
        'id': 'r1',
        'order_id': 'o1',
        'amount': 1000,
        'reason': 'damaged_product',
        'note': 'caja rota',
        'status': 'approved',
        'created_at': '2026-11-29T10:00:00Z',
        'resolved_at': '2026-11-29T10:00:05Z',
      }).toDomain();

      expect(refund.id, 'r1');
      expect(refund.orderId, 'o1');
      expect(refund.amount, 1000);
      expect(refund.reason, RefundReason.damagedProduct);
      expect(refund.note, 'caja rota');
      expect(refund.status, RefundStatus.approved);
      expect(refund.createdAt, DateTime.utc(2026, 11, 29, 10));
      expect(refund.resolvedAt, DateTime.utc(2026, 11, 29, 10, 0, 5));
    });

    test('un reembolso pendiente no tiene nota ni fecha de resolución', () {
      final refund = OrderRefundModel.fromJson({
        'id': 'r2',
        'order_id': 'o1',
        'amount': 500,
        'reason': 'other',
        'note': null,
        'status': 'pending',
        'created_at': '2026-11-29T10:00:00Z',
        'resolved_at': null,
      }).toDomain();

      expect(refund.status, RefundStatus.pending);
      expect(refund.note, isNull);
      expect(refund.resolvedAt, isNull);
    });
  });

  group('RefundResultModel', () {
    RefundResult parse(Map<String, dynamic> json) =>
        RefundResultModel.fromJson(json).toDomain();

    test('approved es aprobado', () {
      final result = parse({'result': 'approved', 'refund_id': 'r1'});

      expect(result.outcome, RefundOutcome.approved);
      expect(result.refundId, 'r1');
    });

    test('pending es pendiente y conserva el mensaje', () {
      final result = parse({
        'result': 'pending',
        'refund_id': 'r1',
        'message': 'Queda pendiente de revisión.',
      });

      expect(result.outcome, RefundOutcome.pending);
      expect(result.message, 'Queda pendiente de revisión.');
    });

    test('un resultado desconocido nunca se toma como aprobado', () {
      final result = parse({'result': 'algo_nuevo', 'refund_id': 'r1'});

      expect(result.outcome, RefundOutcome.pending);
    });
  });

  group('enums', () {
    test('cada motivo se reconoce por su valor', () {
      for (final reason in RefundReason.values) {
        expect(RefundReason.fromValue(reason.value), reason);
      }
    });

    test('cada estado se reconoce por su valor', () {
      for (final status in RefundStatus.values) {
        expect(RefundStatus.fromValue(status.value), status);
      }
    });

    test('un valor desconocido lanza un error', () {
      expect(() => RefundStatus.fromValue('raro'), throwsStateError);
      expect(() => RefundReason.fromValue('raro'), throwsStateError);
    });
  });
}
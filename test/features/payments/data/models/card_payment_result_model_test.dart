import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/payments/data/models/card_payment_result_model.dart';
import 'package:fruti_express_jahr_admin/features/payments/domain/entities/card_payment_result.dart';

void main() {
  CardPaymentResult parse(Map<String, dynamic> json) =>
      CardPaymentResultModel.fromJson(json).toDomain();

  group('CardPaymentResultModel', () {
    test('un pago aprobado', () {
      final result = parse({'result': 'approved', 'order_id': 'o1'});

      expect(result.status, CardPaymentStatus.approved);
      expect(result.orderId, 'o1');
      expect(result.message, isNull);
    });

    test('un pago rechazado conserva el mensaje del servidor', () {
      final result = parse({
        'result': 'rejected',
        'order_id': 'o1',
        'message': 'Tu banco rechazó el pago.',
      });

      expect(result.status, CardPaymentStatus.rejected);
      expect(result.message, 'Tu banco rechazó el pago.');
    });

    test('un pago pendiente', () {
      final result = parse({'result': 'pending', 'order_id': 'o1'});

      expect(result.status, CardPaymentStatus.pending);
    });

    test('un resultado desconocido se trata como pendiente, nunca como aprobado', () {
      final result = parse({'result': 'algo_nuevo', 'order_id': 'o1'});

      expect(result.status, CardPaymentStatus.pending);
    });
  });
}
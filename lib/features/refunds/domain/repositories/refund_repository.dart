// repositories/refund_repository.dart
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/order_refund.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/refund_result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_reason.dart';

abstract class RefundRepository {
  ResultTask<RefundResult> requestRefund({
    required String orderId,
    required int amount,
    required RefundReason reason,
    String? note,
  });

  ResultTask<List<OrderRefund>> getByOrder(String orderId);
}
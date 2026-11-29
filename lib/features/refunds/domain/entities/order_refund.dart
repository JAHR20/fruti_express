// entities/order_refund.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_reason.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_status.dart';

part 'order_refund.freezed.dart';

@freezed
abstract class OrderRefund with _$OrderRefund {
  const factory OrderRefund({
    required String id,
    required String orderId,
    required int amount, // centavos
    required RefundReason reason,
    String? note,
    required RefundStatus status,
    required DateTime createdAt,
    DateTime? resolvedAt,
  }) = _OrderRefund;
}
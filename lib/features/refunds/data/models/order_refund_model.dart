// order_refund_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/order_refund.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_reason.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_status.dart';

part 'order_refund_model.freezed.dart';
part 'order_refund_model.g.dart';

@freezed
abstract class OrderRefundModel with _$OrderRefundModel {
  const OrderRefundModel._();

  const factory OrderRefundModel({
    required String id,
    @JsonKey(name: 'order_id') required String orderId,
    required int amount,
    required String reason,
    String? note,
    required String status,
    @JsonKey(name: 'created_at') required DateTime createdAt,
    @JsonKey(name: 'resolved_at') DateTime? resolvedAt,
  }) = _OrderRefundModel;

  factory OrderRefundModel.fromJson(Map<String, dynamic> json) =>
      _$OrderRefundModelFromJson(json);

  OrderRefund toDomain() => OrderRefund(
    id: id,
    orderId: orderId,
    amount: amount,
    reason: RefundReason.fromValue(reason),
    note: note,
    status: RefundStatus.fromValue(status),
    createdAt: createdAt,
    resolvedAt: resolvedAt,
  );
}
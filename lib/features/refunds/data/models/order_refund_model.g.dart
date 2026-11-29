// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'order_refund_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_OrderRefundModel _$OrderRefundModelFromJson(Map<String, dynamic> json) =>
    _OrderRefundModel(
      id: json['id'] as String,
      orderId: json['order_id'] as String,
      amount: (json['amount'] as num).toInt(),
      reason: json['reason'] as String,
      note: json['note'] as String?,
      status: json['status'] as String,
      createdAt: DateTime.parse(json['created_at'] as String),
      resolvedAt: json['resolved_at'] == null
          ? null
          : DateTime.parse(json['resolved_at'] as String),
    );

Map<String, dynamic> _$OrderRefundModelToJson(_OrderRefundModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'order_id': instance.orderId,
      'amount': instance.amount,
      'reason': instance.reason,
      'note': instance.note,
      'status': instance.status,
      'created_at': instance.createdAt.toIso8601String(),
      'resolved_at': instance.resolvedAt?.toIso8601String(),
    };

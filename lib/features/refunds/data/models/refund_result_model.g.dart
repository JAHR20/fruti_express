// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'refund_result_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RefundResultModel _$RefundResultModelFromJson(Map<String, dynamic> json) =>
    _RefundResultModel(
      result: json['result'] as String,
      refundId: json['refund_id'] as String,
      message: json['message'] as String?,
    );

Map<String, dynamic> _$RefundResultModelToJson(_RefundResultModel instance) =>
    <String, dynamic>{
      'result': instance.result,
      'refund_id': instance.refundId,
      'message': instance.message,
    };

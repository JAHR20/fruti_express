// refund_result_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/refund_result.dart';

part 'refund_result_model.freezed.dart';
part 'refund_result_model.g.dart';

@freezed
abstract class RefundResultModel with _$RefundResultModel {
  const RefundResultModel._();

  const factory RefundResultModel({
    required String result,
    @JsonKey(name: 'refund_id') required String refundId,
    String? message,
  }) = _RefundResultModel;

  factory RefundResultModel.fromJson(Map<String, dynamic> json) =>
      _$RefundResultModelFromJson(json);

  RefundResult toDomain() => RefundResult(
    refundId: refundId,
    outcome: result == 'approved'
        ? RefundOutcome.approved
        : RefundOutcome.pending,
    message: message,
  );
}
// entities/refund_result.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'refund_result.freezed.dart';

enum RefundOutcome { approved, pending }

@freezed
abstract class RefundResult with _$RefundResult {
  const factory RefundResult({
    required String refundId,
    required RefundOutcome outcome,
    String? message,
  }) = _RefundResult;
}
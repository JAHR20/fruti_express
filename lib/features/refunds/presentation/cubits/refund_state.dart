// cubit/refund_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/order_refund.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/refund_result.dart';

part 'refund_state.freezed.dart';

@freezed
abstract class RefundState with _$RefundState {
  const factory RefundState({
    @Default([]) List<OrderRefund> refunds,
    @Default(false) bool isLoading,
    @Default(false) bool isSubmitting,
    String? errorMessage,
    RefundResult? lastResult,
  }) = _RefundState;
}
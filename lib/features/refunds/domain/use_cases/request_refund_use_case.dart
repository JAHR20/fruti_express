// use_cases/request_refund_use_case.dart
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/refund_result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_reason.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/repositories/refund_repository.dart';

class RequestRefundUseCase {
  final RefundRepository _repository;
  RequestRefundUseCase(this._repository);

  ResultTask<RefundResult> execute({
    required String orderId,
    required int amount,
    required RefundReason reason,
    String? note,
  }) => _repository.requestRefund(
    orderId: orderId,
    amount: amount,
    reason: reason,
    note: note,
  );
}
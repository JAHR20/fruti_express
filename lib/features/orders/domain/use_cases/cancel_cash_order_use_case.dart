import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/cancellation_reason.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/repositories/order_repository.dart';

class CancelCashOrderUseCase {
  final OrderRepository _repository;

  CancelCashOrderUseCase(this._repository);

  ResultTask<Unit> execute({
    required String orderId,
    required CancellationReason reason,
    String? note,
  }) => _repository.cancelCashOrder(
    orderId: orderId,
    reason: reason,
    note: note,
  );
}
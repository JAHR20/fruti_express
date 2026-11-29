// use_cases/get_order_refunds_use_case.dart
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/order_refund.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/repositories/refund_repository.dart';

class GetOrderRefundsUseCase {
  final RefundRepository _repository;
  GetOrderRefundsUseCase(this._repository);

  ResultTask<List<OrderRefund>> execute({required String orderId}) =>
      _repository.getByOrder(orderId);
}
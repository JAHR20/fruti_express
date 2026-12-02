import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/repositories/order_repository.dart';

class ConfirmCashOrderUseCase {
  final OrderRepository _repository;

  ConfirmCashOrderUseCase(this._repository);

  ResultTask<Unit> execute({required String orderId}) =>
      _repository.confirmCashOrder(orderId: orderId);
}
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/repositories/order_repository.dart';

class AssignDriverAndPrepareUseCase {
  final OrderRepository _repository;

  AssignDriverAndPrepareUseCase(this._repository);

  ResultTask<Unit> execute({
    required String orderId,
    required String driverId,
  }) => _repository.assignDriverAndPrepare(
    orderId: orderId,
    driverId: driverId,
  );
}
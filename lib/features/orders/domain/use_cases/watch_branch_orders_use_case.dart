import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/repositories/order_repository.dart';

class WatchBranchOrdersUseCase {
  final OrderRepository _repository;

  WatchBranchOrdersUseCase(this._repository);

  ResultStream<List<Order>> execute(String branchId) =>
      _repository.watchByBranch(branchId);
}
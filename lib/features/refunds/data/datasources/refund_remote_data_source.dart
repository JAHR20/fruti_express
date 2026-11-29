// refund_remote_data_source.dart
import 'package:fruti_express_jahr_admin/features/refunds/data/models/order_refund_model.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/models/refund_result_model.dart';

abstract class RefundRemoteDataSource {
  Future<RefundResultModel> requestRefund({
    required String orderId,
    required int amount,
    required String reason,
    String? note,
  });

  Future<List<OrderRefundModel>> getByOrder(String orderId);
}
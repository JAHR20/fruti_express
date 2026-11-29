import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/supabase_handle_exception.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/datasources/refund_remote_data_source.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/order_refund.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/refund_result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_reason.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/repositories/refund_repository.dart';

class RefundRepositoryImpl
    with SupabaseHandleException
    implements RefundRepository {
  final RefundRemoteDataSource remoteDataSource;

  RefundRepositoryImpl(this.remoteDataSource);

  @override
  ResultTask<RefundResult> requestRefund({
    required String orderId,
    required int amount,
    required RefundReason reason,
    String? note,
  }) => TaskEither.tryCatch(() async {
    final model = await remoteDataSource.requestRefund(
      orderId: orderId,
      amount: amount,
      reason: reason.value,
      note: note,
    );
    return model.toDomain();
  }, handleException);

  @override
  ResultTask<List<OrderRefund>> getByOrder(String orderId) =>
      TaskEither.tryCatch(() async {
        final models = await remoteDataSource.getByOrder(orderId);
        return models.map((m) => m.toDomain()).toList();
      }, handleException);
}
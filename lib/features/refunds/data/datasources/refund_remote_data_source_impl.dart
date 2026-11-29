// refund_remote_data_source_impl.dart
import 'package:fruti_express_jahr_admin/features/refunds/data/datasources/refund_remote_data_source.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/models/order_refund_model.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/models/refund_result_model.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class RefundRemoteDataSourceImpl implements RefundRemoteDataSource {
  final SupabaseClient _supabase;

  RefundRemoteDataSourceImpl(this._supabase);

  @override
  Future<RefundResultModel> requestRefund({
    required String orderId,
    required int amount,
    required String reason,
    String? note,
  }) async {
    try {
      final response = await _supabase.functions.invoke(
        'refund-order',
        body: {
          'order_id': orderId,
          'amount': amount,
          'reason': reason,
          if (note != null) 'note': note,
        },
      );

      final data = response.data;
      if (data is! Map) {
        throw const FormatException(
          'La respuesta del reembolso no tiene un formato válido.',
        );
      }
      return RefundResultModel.fromJson(Map<String, dynamic>.from(data));
    } on FunctionException catch (e) {
      final details = e.details;

      // Un resultado incierto no es un error: el reembolso quedó pendiente
      // de revisión y el admin no debe volver a pedirlo.
      if (details is Map &&
          details['result'] == 'pending' &&
          details['refund_id'] is String) {
        return RefundResultModel.fromJson(Map<String, dynamic>.from(details));
      }

      final message = details is Map
          ? (details['error'] ?? details['message'])?.toString()
          : null;
      throw Exception(message ?? 'No se pudo procesar el reembolso.');
    }
  }

  @override
  Future<List<OrderRefundModel>> getByOrder(String orderId) async {
    final rows = await _supabase
        .from('order_refunds')
        .select('id, order_id, amount, reason, note, status, created_at, resolved_at')
        .eq('order_id', orderId)
        .order('created_at', ascending: false);

    return rows
        .map((row) => OrderRefundModel.fromJson(Map<String, dynamic>.from(row)))
        .toList();
  }
}
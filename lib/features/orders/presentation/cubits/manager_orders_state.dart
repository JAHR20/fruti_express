import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';

part 'manager_orders_state.freezed.dart';

enum ManagerOrdersStatus {
  /// Todavía no se ha elegido sucursal.
  initial,

  /// Esperando los primeros datos.
  loading,

  /// Hay datos (la lista puede estar vacía).
  ready,

  /// Falló antes de tener datos.
  failure,
}

@freezed
abstract class ManagerOrdersState with _$ManagerOrdersState {
  const factory ManagerOrdersState({
    @Default(ManagerOrdersStatus.initial) ManagerOrdersStatus status,
    @Default([]) List<Order> orders,

    /// Pedido sobre el que hay una acción en curso.
    String? processingOrderId,

    /// Último error. Con la lista cargada se muestra como aviso.
    String? errorMessage,
  }) = _ManagerOrdersState;
}

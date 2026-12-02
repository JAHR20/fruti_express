import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';

part 'driver_orders_state.freezed.dart';

enum DriverOrdersStatus {
  /// Todavía no se ha empezado a observar.
  initial,

  /// Esperando los primeros datos.
  loading,

  /// Hay datos (la lista puede estar vacía).
  ready,

  /// Falló antes de tener datos.
  failure,
}

@freezed
abstract class DriverOrdersState with _$DriverOrdersState {
  const factory DriverOrdersState({
    @Default(DriverOrdersStatus.initial) DriverOrdersStatus status,
    @Default([]) List<Order> orders,

    /// Pedido sobre el que hay una acción en curso.
    String? processingOrderId,

    /// Último error. Con la lista cargada se muestra como aviso.
    String? errorMessage,
  }) = _DriverOrdersState;
}
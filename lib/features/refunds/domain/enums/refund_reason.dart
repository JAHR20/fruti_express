// enums/refund_reason.dart
enum RefundReason {
  cancelledOrder('cancelled_order', 'Pedido cancelado'),
  failedDelivery('failed_delivery', 'Entrega fallida'),
  damagedProduct('damaged_product', 'Producto dañado'),
  missingProduct('missing_product', 'Producto faltante'),
  customerRequest('customer_request', 'Solicitud del cliente'),
  other('other', 'Otro');

  final String value;
  final String label;
  const RefundReason(this.value, this.label);

  static RefundReason fromValue(String value) =>
      RefundReason.values.firstWhere((r) => r.value == value);
}
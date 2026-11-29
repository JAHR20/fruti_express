// enums/refund_status.dart
enum RefundStatus {
  pending('pending', 'Pendiente'),
  approved('approved', 'Aprobado'),
  failed('failed', 'Fallido');

  final String value;
  final String label;
  const RefundStatus(this.value, this.label);

  static RefundStatus fromValue(String value) =>
      RefundStatus.values.firstWhere((s) => s.value == value);
}
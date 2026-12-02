// widgets/refund_dialog.dart
import 'package:material_ui/material_ui.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_reason.dart';

class RefundRequestData {
  final int amount; // centavos
  final RefundReason reason;
  final String? note;
  const RefundRequestData({
    required this.amount,
    required this.reason,
    this.note,
  });
}

/// El diálogo solo devuelve los datos; quien lo llama ejecuta el reembolso.
Future<RefundRequestData?> showRefundDialog(
  BuildContext context, {
  required int available,
}) {
  return showDialog<RefundRequestData>(
    context: context,
    builder: (_) => _RefundDialog(available: available),
  );
}

class _RefundDialog extends StatefulWidget {
  final int available;
  const _RefundDialog({required this.available});

  @override
  State<_RefundDialog> createState() => _RefundDialogState();
}

class _RefundDialogState extends State<_RefundDialog> {
  late final TextEditingController _amountController;
  final TextEditingController _noteController = TextEditingController();
  RefundReason _reason = RefundReason.other;
  String? _error;

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(
      text: (widget.available / 100).toStringAsFixed(2),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int? _parseCentavos(String text) {
    final match = RegExp(r'^(\d+)(?:[.,](\d{1,2}))?$').firstMatch(text.trim());
    if (match == null) return null;
    final pesos = int.parse(match.group(1)!);
    final cents = int.parse((match.group(2) ?? '').padRight(2, '0'));
    return pesos * 100 + cents;
  }

  void _confirm() {
    final amount = _parseCentavos(_amountController.text);
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Escribe un monto válido.');
      return;
    }
    if (amount > widget.available) {
      setState(() => _error = 'Supera el saldo disponible.');
      return;
    }
    final note = _noteController.text.trim();
    Navigator.of(context).pop(
      RefundRequestData(
        amount: amount,
        reason: _reason,
        note: note.isEmpty ? null : note,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AlertDialog(
      title: const Text('Reembolsar pedido'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Disponible: ${CurrencyFormatter.format(widget.available)}',
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: 'Monto',
                prefixText: '\$ ',
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<RefundReason>(
              initialValue: _reason,
              decoration: const InputDecoration(labelText: 'Motivo'),
              items: RefundReason.values
                  .map((r) => DropdownMenuItem(value: r, child: Text(r.label)))
                  .toList(),
              onChanged: (r) {
                if (r != null) setState(() => _reason = r);
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              maxLength: 200,
              decoration: const InputDecoration(labelText: 'Nota (opcional)'),
            ),
            const SizedBox(height: 4),
            Text(
              'El dinero se devuelve a la tarjeta del cliente. No se puede deshacer.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _confirm, child: const Text('Reembolsar')),
      ],
    );
  }
}
import 'package:material_ui/material_ui.dart';

class DeactivateCustomerDialog extends StatefulWidget {
  const DeactivateCustomerDialog({super.key});

  @override
  State<DeactivateCustomerDialog> createState() =>
      _DeactivateCustomerDialogState();
}

class _DeactivateCustomerDialogState extends State<DeactivateCustomerDialog> {
  final _controller = TextEditingController();

  bool get _hasReason => _controller.text.trim().isNotEmpty;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return AlertDialog(
      title: const Text('Desactivar cliente'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'El cliente no podrá iniciar sesión ni hacer pedidos en ninguna '
            'sucursal. Solo un administrador puede reactivarlo.',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            maxLength: 200,
            maxLines: 3,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              labelText: 'Motivo',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.error,
            foregroundColor: colorScheme.onError,
          ),
          onPressed: _hasReason
              ? () => Navigator.pop(context, _controller.text.trim())
              : null,
          child: const Text('Desactivar'),
        ),
      ],
    );
  }
}
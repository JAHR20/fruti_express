import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/widgets/section_card.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/order_refund.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/entities/refund_result.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_status.dart';
import 'package:fruti_express_jahr_admin/features/refunds/presentation/cubits/refund_cubit.dart';
import 'package:fruti_express_jahr_admin/features/refunds/presentation/cubits/refund_state.dart';
import 'package:fruti_express_jahr_admin/features/refunds/presentation/widgets/refund_dialog.dart';
// + el import de tu instancia global `sl`

class RefundSection extends StatelessWidget {
  final Order order;
  const RefundSection({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<RefundCubit>()..load(order.id),
      child: _RefundView(order: order),
    );
  }
}

class _RefundView extends StatelessWidget {
  final Order order;
  const _RefundView({required this.order});

  int _available(List<OrderRefund> refunds) {
    final committed = refunds
        .where((r) => r.status != RefundStatus.failed)
        .fold<int>(0, (sum, r) => sum + r.amount);
    return order.total - committed;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return BlocListener<RefundCubit, RefundState>(
      listenWhen: (p, c) =>
          p.lastResult != c.lastResult || p.errorMessage != c.errorMessage,
      listener: (context, state) {
        final messenger = ScaffoldMessenger.of(context);
        if (state.errorMessage != null) {
          messenger.showSnackBar(SnackBar(content: Text(state.errorMessage!)));
        } else if (state.lastResult != null) {
          messenger.showSnackBar(
            SnackBar(
              content: Text(
                state.lastResult!.outcome == RefundOutcome.approved
                    ? 'Reembolso realizado.'
                    : 'El reembolso quedó pendiente de revisión.',
              ),
            ),
          );
        }
      },
      child: BlocBuilder<RefundCubit, RefundState>(
        builder: (context, state) {
          final available = _available(state.refunds);

          return SectionCard(
            title: 'Reembolsos',
            icon: Icons.payments_outlined,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (state.isLoading && state.refunds.isEmpty)
                  const Center(child: CircularProgressIndicator())
                else if (state.refunds.isEmpty)
                  const Text('Sin reembolsos.')
                else
                  ...state.refunds.map((r) {
                    final color = switch (r.status) {
                      RefundStatus.approved => colorScheme.primary,
                      RefundStatus.pending => colorScheme.tertiary,
                      RefundStatus.failed => colorScheme.error,
                    };
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              '${CurrencyFormatter.format(r.amount)} · ${r.reason.label}',
                            ),
                          ),
                          Text(
                            r.status.label,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: (available <= 0 || state.isSubmitting)
                        ? null
                        : () async {
                            final data = await showRefundDialog(
                              context,
                              available: available,
                            );
                            if (data == null || !context.mounted) return;
                            context.read<RefundCubit>().submit(
                              orderId: order.id,
                              amount: data.amount,
                              reason: data.reason,
                              note: data.note,
                            );
                          },
                    icon: state.isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.undo),
                    label: Text(
                      available <= 0 ? 'Totalmente reembolsado' : 'Reembolsar',
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
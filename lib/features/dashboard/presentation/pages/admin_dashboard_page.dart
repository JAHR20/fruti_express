import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/core/utils/failure_translator.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_state.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/presentation/cubits/dashboard_cubit.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/presentation/cubits/dashboard_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/router/order_routes.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/extensions/profile_permissions_extension.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class AdminDashboardPage extends StatefulWidget {
  final AppUser currentUser;
  const AdminDashboardPage({super.key, required this.currentUser});

  @override
  State<AdminDashboardPage> createState() => _AdminDashboardPageState();
}

class _AdminDashboardPageState extends State<AdminDashboardPage> {
  String? _selectedBranchId;

  @override
  void initState() {
    super.initState();
    if (widget.currentUser.isAdmin) {
      context.read<BranchCubit>().loadBranches();
    } else {
      _selectedBranchId = widget.currentUser.branchId;
      if (_selectedBranchId != null) {
        context.read<DashboardCubit>().loadSummary(_selectedBranchId!);
      }
    }
  }

  void _selectBranch(String branchId) {
    setState(() => _selectedBranchId = branchId);
    context.read<DashboardCubit>().loadSummary(branchId);
  }

  Future<void> _refresh() async {
    final branchId = _selectedBranchId;
    if (branchId == null) return;
    await context.read<DashboardCubit>().loadSummary(branchId);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // El encargado sin sucursal no puede ver el resumen.
    if (!widget.currentUser.isAdmin && _selectedBranchId == null) {
      return Center(
        child: Text(
          translateFailure(
            const Failure.validation(FailureCode.managerProfileHasNoBranch),
          ),
          style: TextStyle(color: colorScheme.error),
        ),
      );
    }

    final body = BlocConsumer<DashboardCubit, DashboardState>(
      listenWhen: (previous, current) =>
          previous.errorMessage != current.errorMessage,
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                state.errorMessage!,
                style: TextStyle(color: colorScheme.onError),
              ),
              backgroundColor: colorScheme.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final summary = state.summary;

        if (summary == null) {
          return Center(
            child: state.isLoading
                ? CircularProgressIndicator(color: colorScheme.secondary)
                : Text(
                    state.errorMessage ?? 'Elige una sucursal',
                    style: TextStyle(color: colorScheme.onSurfaceVariant),
                  ),
          );
        }

        return RefreshIndicator(
          color: colorScheme.primary,
          onRefresh: _refresh,
          child: _SummaryView(
            summary: summary,
            onOpenOrders: (status) =>
                context.go(OrderRoutes.adminOrdersPathWithStatus(status)),
          ),
        );
      },
    );

    if (!widget.currentUser.isAdmin) return body;

    return Column(
      children: [
        BlocConsumer<BranchCubit, BranchState>(
          listenWhen: (previous, current) =>
              previous.branches != current.branches,
          listener: (context, state) {
            // Al cargar las sucursales, el admin empieza con la primera activa.
            if (_selectedBranchId != null) return;
            final active = state.branches.where((b) => b.active);
            if (active.isNotEmpty) _selectBranch(active.first.id);
          },
          builder: (context, state) {
            final active = state.branches.where((b) => b.active).toList();
            final selected = active.any((b) => b.id == _selectedBranchId)
                ? _selectedBranchId
                : null;

            return Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: DropdownButtonFormField<String>(
                initialValue: selected,
                decoration: const InputDecoration(
                  labelText: 'Sucursal',
                  border: OutlineInputBorder(),
                ),
                items: [
                  for (final branch in active)
                    DropdownMenuItem(
                      value: branch.id,
                      child: Text(branch.name),
                    ),
                ],
                onChanged: (id) {
                  if (id != null) _selectBranch(id);
                },
              ),
            );
          },
        ),
        Expanded(child: body),
      ],
    );
  }
}

class _SummaryView extends StatelessWidget {
  final DashboardSummary summary;
  final void Function(OrderStatus status) onOpenOrders;
  const _SummaryView({required this.summary, required this.onOpenOrders});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(12),
      children: [
        Row(
          children: [
            Expanded(
              child: _StatCard(
                title: 'Ventas de hoy',
                value: CurrencyFormatter.format(summary.todaysSales),
                icon: Icons.attach_money,
                large: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _StatCard(
                title: 'Pedidos de hoy',
                value: '${summary.todaysTotalOrders}',
                icon: Icons.receipt_long,
                large: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          'Pedidos en curso',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 2.1,
          children: [
            _StatCard(
              title: 'Por aceptar',
              value: '${summary.pendingOrders}',
              icon: Icons.pending_actions,
              highlight: summary.pendingOrders > 0,
              onTap: () => onOpenOrders(OrderStatus.pendingPayment),
            ),
            _StatCard(
              title: 'Por preparar',
              value: '${summary.confirmedOrders}',
              icon: Icons.inventory_2,
              highlight: summary.confirmedOrders > 0,
              onTap: () => onOpenOrders(OrderStatus.confirmed),
            ),
            _StatCard(
              title: 'Preparando',
              value: '${summary.preparingOrders}',
              icon: Icons.restaurant,
              onTap: () => onOpenOrders(OrderStatus.preparing)
            ),
            _StatCard(
              title: 'En camino',
              value: '${summary.onTheWayOrders}',
              icon: Icons.delivery_dining,
              onTap: () => onOpenOrders(OrderStatus.onTheWay)
            ),
          ],
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool large;
  final bool highlight;
  final VoidCallback? onTap;

  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
    this.large = false,
    this.highlight = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 2,
      color: colorScheme.surface,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: highlight
            ? BorderSide(color: colorScheme.secondary, width: 1.5)
            : BorderSide.none,
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: large ? colorScheme.primary : colorScheme.secondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style:
                      (large
                              ? textTheme.headlineMedium
                              : textTheme.headlineSmall)
                          ?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: colorScheme.onSurface,
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

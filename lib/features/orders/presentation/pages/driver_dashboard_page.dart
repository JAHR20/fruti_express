import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/driver_section.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/services/contact_service.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/driver_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/driver_orders_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/pages/driver_orders_page.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/pages/driver_summary_page.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/widgets/driver_drawer.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/edit_profile_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/pages/edit_profile_page.dart';

class DriverDashboardPage extends StatefulWidget {
  const DriverDashboardPage({super.key});

  @override
  State<DriverDashboardPage> createState() => _DriverDashboardPageState();
}

class _DriverDashboardPageState extends State<DriverDashboardPage> {
  DriverOrdersCubit? _cubit;
  DriverSection _section = DriverSection.orders;

  @override
  void initState() {
    super.initState();
    _cubit = context.read<DriverOrdersCubit>();
    final profile = (context.read<AuthCubit>().state as AuthAuthenticated).user;
    _cubit!.startWatching(profile.id);
  }

  @override
  void dispose() {
    _cubit?.stopWatching();
    super.dispose();
  }

  void _navigate(DriverSection section) {
    setState(() => _section = section);
    Navigator.of(context).pop();
  }

  Future<void> _refresh() async {
    final profile = (context.read<AuthCubit>().state as AuthAuthenticated).user;
    _cubit?.startWatching(profile.id);
  }

  String get _title => switch (_section) {
    DriverSection.orders => 'Mis Pedidos',
    DriverSection.summary => 'Resumen del Día',
    DriverSection.profile => 'Mi Perfil',
  };

  @override
  Widget build(BuildContext context) {
    final profile = (context.read<AuthCubit>().state as AuthAuthenticated).user;
    var colorScheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      drawer: DriverDrawer(
        user: profile,
        activeSection: _section,
        onNavigate: _navigate,
        onLogout: () => context.read<AuthCubit>().logout(),
      ),
      body: BlocConsumer<DriverOrdersCubit, DriverOrdersState>(
        // Con la lista cargada, un error solo se avisa: no tapa los pedidos.
        listenWhen: (previous, current) =>
            current.status == DriverOrdersStatus.ready &&
            current.errorMessage != null &&
            current.errorMessage != previous.errorMessage,
        listener: (context, state) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: colorScheme.error,
              ),
            );
        },
        builder: (context, state) {
          return switch (state.status) {
            DriverOrdersStatus.initial => const SizedBox.shrink(),
            DriverOrdersStatus.loading => Center(
              child: CircularProgressIndicator(
                color: colorScheme.primaryContainer,
              ),
            ),
            DriverOrdersStatus.failure => _ErrorView(
              message: state.errorMessage ?? 'Ha ocurrido un error inesperado.',
              onRetry: () => _cubit?.startWatching(profile.id),
            ),
            DriverOrdersStatus.ready => _buildSection(
              orders: state.orders,
              actionOrderId: state.processingOrderId,
            ),
          };
        },
      ),
    );
  }

  Widget _buildSection({
    required List<Order> orders,
    required String? actionOrderId,
  }) {
    return switch (_section) {
      DriverSection.orders => DriverOrdersPage(
        orders: orders,
        activeOrderId: actionOrderId,
        contactService: sl<ContactService>(),
        onDepartForDelivery: (id) => _cubit?.departForDelivery(id),
        onRefresh: _refresh,
      ),
      DriverSection.summary => DriverSummaryPage(orders: orders),
      DriverSection.profile => BlocProvider(
        create: (_) => sl<EditProfileCubit>(),
        child: EditProfileBody(
          onSaved: () {
            setState(() {
              _section = DriverSection.orders;
            });
          },
        ),
      ),
    };
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 48,
            color: Theme.of(context).colorScheme.error,
          ),
          const SizedBox(height: 12),
          Text(message, textAlign: TextAlign.center),
          const SizedBox(height: 16),
          FilledButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_state.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/domain/entities/dashboard_summary.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/presentation/cubits/dashboard_cubit.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/presentation/cubits/dashboard_state.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/presentation/pages/admin_dashboard_page.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/router/order_routes.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/cubit_driver.dart';
import '../../../../helpers/fakes.dart';

class _MockDashboardCubit extends Mock implements DashboardCubit {}

class _MockBranchCubit extends Mock implements BranchCubit {}

DashboardSummary _summary({
  int pending = 0,
  int confirmed = 1,
  int preparing = 2,
  int onTheWay = 3,
  int sales = 125000,
  int total = 9,
}) {
  return DashboardSummary(
    pendingOrders: pending,
    confirmedOrders: confirmed,
    preparingOrders: preparing,
    onTheWayOrders: onTheWay,
    todaysSales: sales,
    todaysTotalOrders: total,
  );
}

Branch _branch(String id, String name, {bool active = true}) {
  return Branch(
    id: id,
    name: name,
    street: 'Calle',
    exteriorNumber: '1',
    postalCode: '96300',
    neighborhood: 'Centro',
    municipality: 'Jáltipan',
    state: 'Veracruz',
    active: active,
    creationDate: DateTime(2026, 1, 1),
  );
}

/// La tarjeta que contiene ese título.
Finder _card(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(Card));

/// El texto `text` dentro de la tarjeta `title`.
Finder _inCard(String title, String text) =>
    find.descendant(of: _card(title), matching: find.text(text));

bool _isHighlighted(WidgetTester tester, String title) {
  final card = tester.widget<Card>(_card(title));
  final shape = card.shape! as RoundedRectangleBorder;
  return shape.side != BorderSide.none;
}

void main() {
  late _MockDashboardCubit dashboardCubit;
  late _MockBranchCubit branchCubit;
  late CubitDriver<DashboardState> dashboard;
  late CubitDriver<BranchState> branches;

  final admin = buildAppUser(id: 'a1', role: UserRole.admin);
  final manager = buildAppUser(
    id: 'm1',
    role: UserRole.manager,
    branchId: 'b1',
  );

  setUp(() {
    dashboardCubit = _MockDashboardCubit();
    branchCubit = _MockBranchCubit();
    dashboard = CubitDriver(dashboardCubit, const DashboardState());
    branches = CubitDriver(branchCubit, const BranchState());
    when(() => dashboardCubit.loadSummary(any())).thenAnswer((_) async {});
    when(() => branchCubit.loadBranches()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await dashboard.dispose();
    await branches.dispose();
  });

  Widget page(AppUser user) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<DashboardCubit>.value(value: dashboardCubit),
        BlocProvider<BranchCubit>.value(value: branchCubit),
      ],
      child: AdminDashboardPage(currentUser: user),
    );
  }

  Future<void> pumpPage(WidgetTester tester, AppUser user) {
    return tester.pumpWidget(MaterialApp(home: Scaffold(body: page(user))));
  }

  void showSummary(DashboardSummary summary) {
    dashboard.emit(DashboardState(summary: summary, branchId: 'b1'));
  }

  group('encargado', () {
    testWidgets('ve el resumen de su sucursal y no ve el selector', (
      tester,
    ) async {
      showSummary(_summary());

      await pumpPage(tester, manager);

      expect(
        _inCard('Ventas de hoy', CurrencyFormatter.format(125000)),
        findsOneWidget,
      );
      expect(_inCard('Pedidos de hoy', '9'), findsOneWidget);
      expect(_inCard('Por aceptar', '0'), findsOneWidget);
      expect(_inCard('Por preparar', '1'), findsOneWidget);
      expect(_inCard('Preparando', '2'), findsOneWidget);
      expect(_inCard('En camino', '3'), findsOneWidget);
      expect(find.text('Sucursal'), findsNothing);
    });

    testWidgets('carga el resumen de su sucursal al abrir la pantalla', (
      tester,
    ) async {
      await pumpPage(tester, manager);

      verify(() => dashboardCubit.loadSummary('b1')).called(1);
      verifyNever(() => branchCubit.loadBranches());
    });

    testWidgets('sin sucursal asignada muestra el aviso y no consulta nada', (
      tester,
    ) async {
      final withoutBranch = buildAppUser(id: 'm2', role: UserRole.manager);

      await pumpPage(tester, withoutBranch);

      expect(
        find.text('Tu perfil de encargado no tiene una sucursal asignada.'),
        findsOneWidget,
      );
      verifyNever(() => dashboardCubit.loadSummary(any()));
    });

    testWidgets('muestra el indicador mientras carga el primer resumen', (
      tester,
    ) async {
      dashboard.emit(const DashboardState(isLoading: true, branchId: 'b1'));

      await pumpPage(tester, manager);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('un error al refrescar se avisa en un SnackBar', (
      tester,
    ) async {
      showSummary(_summary());
      await pumpPage(tester, manager);

      dashboard.emit(
        DashboardState(
          summary: _summary(),
          branchId: 'b1',
          errorMessage: 'No se pudo cargar el resumen.',
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('No se pudo cargar el resumen.'), findsOneWidget);
    });
  });

  group('resaltado de contadores', () {
    testWidgets('resalta "Por aceptar" cuando hay pedidos nuevos', (
      tester,
    ) async {
      showSummary(_summary(pending: 2, confirmed: 0, preparing: 5, onTheWay: 5));

      await pumpPage(tester, manager);

      expect(_isHighlighted(tester, 'Por aceptar'), isTrue);
      expect(_isHighlighted(tester, 'Por preparar'), isFalse);
      expect(_isHighlighted(tester, 'Preparando'), isFalse);
      expect(_isHighlighted(tester, 'En camino'), isFalse);
    });

    testWidgets('resalta "Por preparar" cuando hay pedidos confirmados', (
      tester,
    ) async {
      showSummary(_summary(pending: 0, confirmed: 3, preparing: 5, onTheWay: 5));

      await pumpPage(tester, manager);

      expect(_isHighlighted(tester, 'Por aceptar'), isFalse);
      expect(_isHighlighted(tester, 'Por preparar'), isTrue);
      expect(_isHighlighted(tester, 'Preparando'), isFalse);
      expect(_isHighlighted(tester, 'En camino'), isFalse);
    });

    testWidgets('sin pedidos pendientes no se resalta ninguna tarjeta', (
      tester,
    ) async {
      showSummary(_summary(pending: 0, confirmed: 0));

      await pumpPage(tester, manager);

      for (final title in ['Por aceptar', 'Por preparar']) {
        expect(_isHighlighted(tester, title), isFalse, reason: title);
      }
    });
  });

  group('admin', () {
    testWidgets('ve el selector y carga las sucursales al abrir', (
      tester,
    ) async {
      await pumpPage(tester, admin);

      expect(find.text('Sucursal'), findsOneWidget);
      expect(find.text('Elige una sucursal'), findsOneWidget);
      verify(() => branchCubit.loadBranches()).called(1);
      verifyNever(() => dashboardCubit.loadSummary(any()));
    });

    testWidgets('al llegar las sucursales empieza con la primera activa', (
      tester,
    ) async {
      await pumpPage(tester, admin);

      branches.emit(
        BranchState(
          branches: [
            _branch('b0', 'Sucursal cerrada', active: false),
            _branch('b1', 'Sucursal A'),
            _branch('b2', 'Sucursal B'),
          ],
        ),
      );
      await tester.pump();

      verify(() => dashboardCubit.loadSummary('b1')).called(1);
    });

    testWidgets('si todas están inactivas no consulta ningún resumen', (
      tester,
    ) async {
      await pumpPage(tester, admin);

      branches.emit(
        BranchState(branches: [_branch('b0', 'Sucursal cerrada', active: false)]),
      );
      await tester.pump();

      verifyNever(() => dashboardCubit.loadSummary(any()));
    });

    testWidgets('el selector solo ofrece sucursales activas y cambia el resumen', (
      tester,
    ) async {
      await pumpPage(tester, admin);
      branches.emit(
        BranchState(
          branches: [
            _branch('b0', 'Sucursal cerrada', active: false),
            _branch('b1', 'Sucursal A'),
            _branch('b2', 'Sucursal B'),
          ],
        ),
      );
      await tester.pump();

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();

      expect(find.text('Sucursal cerrada'), findsNothing);

      await tester.tap(find.text('Sucursal B').last);
      await tester.pumpAndSettle();

      verify(() => dashboardCubit.loadSummary('b2')).called(1);
    });
  });

  group('navegación desde las tarjetas', () {
    const destinations = {
      'Por aceptar': OrderStatus.pendingPayment,
      'Por preparar': OrderStatus.confirmed,
      'Preparando': OrderStatus.preparing,
      'En camino': OrderStatus.onTheWay,
    };

    for (final entry in destinations.entries) {
      testWidgets(
        'tocar "${entry.key}" abre los pedidos con status=${entry.value.name}',
        (tester) async {
          showSummary(_summary());
          final router = GoRouter(
            routes: [
              GoRoute(
                path: '/',
                builder: (_, __) => Scaffold(body: page(manager)),
              ),
              GoRoute(
                path: OrderRoutes.adminOrdersPath,
                builder: (_, state) => Text(
                  'pedidos:${state.uri.queryParameters['status']}',
                ),
              ),
            ],
          );

          await tester.pumpWidget(MaterialApp.router(routerConfig: router));
          await tester.tap(find.text(entry.key));
          await tester.pumpAndSettle();

          expect(find.text('pedidos:${entry.value.name}'), findsOneWidget);
        },
      );
    }
  });
}
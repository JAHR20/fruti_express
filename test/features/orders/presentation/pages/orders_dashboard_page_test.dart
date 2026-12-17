import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/enums/payment_method_type.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_state.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/cancellation_reason.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/drivers_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/drivers_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/manager_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/manager_orders_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/pages/orders_dashboard_page.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/widgets/assign_driver_sheet.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/widgets/manager_order_card.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/cubit_driver.dart';
import '../../../../helpers/fakes.dart';

class _MockAuthCubit extends Mock implements AuthCubit {}

class _MockManagerOrdersCubit extends Mock implements ManagerOrdersCubit {}

class _MockDriversCubit extends Mock implements DriversCubit {}

class _MockBranchCubit extends Mock implements BranchCubit {}

const _cash = PaymentMethodType.cashOnDelivery;
final _card = PaymentMethodType.values.firstWhere(
  (m) => m != PaymentMethodType.cashOnDelivery,
);

// El encabezado de la tarjeta recorta el id a 13 caracteres: debe ser largo.
String _id(int n) => 'o$n-000000000000';

Order _order(
  int n,
  String customer,
  OrderStatus status,
  PaymentMethodType method,
) {
  return buildOrder(id: _id(n)).copyWith(
    customerNameSnapshot: customer,
    status: status,
    paymentMethod: method,
  );
}

Branch _branch(String id, String name) {
  return Branch(
    id: id,
    name: name,
    street: 'Calle',
    exteriorNumber: '1',
    postalCode: '96300',
    neighborhood: 'Centro',
    municipality: 'Jáltipan',
    state: 'Veracruz',
    active: true,
    creationDate: DateTime(2026, 1, 1),
  );
}

/// La tarjeta del pedido de ese cliente.
Finder _card0(String customer) => find.ancestor(
  of: find.text(customer),
  matching: find.byType(ManagerOrderCard),
);

/// Un elemento dentro de la tarjeta de ese cliente.
Finder _inCard(String customer, Finder what) =>
    find.descendant(of: _card0(customer), matching: what);

void main() {
  late _MockAuthCubit authCubit;
  late _MockManagerOrdersCubit ordersCubit;
  late _MockDriversCubit driversCubit;
  late _MockBranchCubit branchCubit;
  late CubitDriver<AuthState> auth;
  late CubitDriver<ManagerOrdersState> orders;
  late CubitDriver<DriversState> drivers;
  late CubitDriver<BranchState> branches;

  final admin = buildAppUser(id: 'a1', role: UserRole.admin);
  final manager = buildAppUser(
    id: 'm1',
    role: UserRole.manager,
    branchId: 'b1',
  );
  final managerWithoutBranch = buildAppUser(id: 'm2', role: UserRole.manager);
  final courier = buildAppUser(
    id: 'd1',
    role: UserRole.deliveryPerson,
    branchId: 'b1',
  );

  setUpAll(() {
    registerFallbackValue(buildAppUser());
    registerFallbackValue(CancellationReason.values.first);
  });

  setUp(() {
    authCubit = _MockAuthCubit();
    ordersCubit = _MockManagerOrdersCubit();
    driversCubit = _MockDriversCubit();
    branchCubit = _MockBranchCubit();
    auth = CubitDriver(authCubit, const AuthState.initial());
    orders = CubitDriver(ordersCubit, const ManagerOrdersState());
    drivers = CubitDriver(driversCubit, const DriversState.initial());
    branches = CubitDriver(branchCubit, const BranchState());

    when(() => ordersCubit.startWatching(any())).thenAnswer((_) {});
    when(() => ordersCubit.stopWatching()).thenAnswer((_) {});
    when(() => ordersCubit.confirmOrder(any())).thenAnswer((_) async {});
    when(
      () => ordersCubit.cancelOrder(
        orderId: any(named: 'orderId'),
        reason: any(named: 'reason'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => ordersCubit.assignDriverAndPrepare(
        orderId: any(named: 'orderId'),
        driverId: any(named: 'driverId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => driversCubit.load(requester: any(named: 'requester')),
    ).thenAnswer((_) async {});
    when(() => branchCubit.loadBranches()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await auth.dispose();
    await orders.dispose();
    await drivers.dispose();
    await branches.dispose();
  });

  Future<void> pumpPage(
    WidgetTester tester,
    AppUser user, {
    OrderStatus? initialStatus,
  }) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    auth.emit(AuthState.authenticated(user));

    // AuthCubit va fuera de MaterialApp: la hoja de repartidores se abre
    // sobre el navegador y lo lee desde ahí, igual que en la app.
    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: authCubit,
        child: MaterialApp(
          home: Scaffold(
            body: MultiBlocProvider(
              providers: [
                BlocProvider<ManagerOrdersCubit>.value(value: ordersCubit),
                BlocProvider<DriversCubit>.value(value: driversCubit),
                BlocProvider<BranchCubit>.value(value: branchCubit),
              ],
              child: OrdersDashboardPage(initialStatus: initialStatus),
            ),
          ),
        ),
      ),
    );
  }

  void showReady(
    List<Order> list, {
    String? processingOrderId,
    String? errorMessage,
  }) {
    orders.emit(
      ManagerOrdersState(
        status: ManagerOrdersStatus.ready,
        orders: list,
        processingOrderId: processingOrderId,
        errorMessage: errorMessage,
      ),
    );
  }

  // Hay animaciones que no terminan (estado vacío, indicadores de carga),
  // así que no se usa pumpAndSettle: se avanza un tiempo fijo.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  final cancelDialog = find.byType(AlertDialog);
  final cancelConfirm = find.descendant(
    of: cancelDialog,
    matching: find.byType(FilledButton),
  );
  final cancelNote = find.descendant(
    of: cancelDialog,
    matching: find.byType(TextField),
  );
  final sheet = find.byType(AssignDriverSheet);
  final sheetConfirm = find.descendant(
    of: sheet,
    matching: find.byType(FilledButton),
  );

  group('al abrir la pantalla', () {
    testWidgets('el encargado empieza a escuchar los pedidos de su sucursal', (
      tester,
    ) async {
      await pumpPage(tester, manager);

      verify(() => ordersCubit.startWatching('b1')).called(1);
      verifyNever(() => branchCubit.loadBranches());
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
    });

    testWidgets('el admin carga las sucursales y espera a que elija una', (
      tester,
    ) async {
      await pumpPage(tester, admin);

      verify(() => branchCubit.loadBranches()).called(1);
      verifyNever(() => ordersCubit.startWatching(any()));
      expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      expect(find.textContaining('para ver sus pedidos'), findsOneWidget);
      expect(
        find.textContaining('no tiene una sucursal asignada'),
        findsNothing,
      );
    });

    testWidgets('un encargado sin sucursal ve el aviso y no consulta nada', (
      tester,
    ) async {
      await pumpPage(tester, managerWithoutBranch);

      expect(
        find.textContaining('no tiene una sucursal asignada'),
        findsOneWidget,
      );
      verifyNever(() => ordersCubit.startWatching(any()));
      expect(find.text('Nuevos'), findsNothing);
    });

    testWidgets('muestra las cinco pestañas', (tester) async {
      await pumpPage(tester, manager);

      for (final label in [
        'Nuevos',
        'Confirmados',
        'Preparando',
        'En Camino',
        'Entregados',
      ]) {
        expect(find.text(label), findsOneWidget, reason: label);
      }
    });
  });

  group('pestaña inicial', () {
    final mixed = [
      _order(1, 'Cliente Uno', OrderStatus.pendingPayment, _cash),
      _order(2, 'Cliente Dos', OrderStatus.confirmed, _cash),
    ];

    testWidgets('sin estado inicial abre en Nuevos', (tester) async {
      showReady(mixed);

      await pumpPage(tester, manager);

      expect(find.text('Cliente Uno'), findsOneWidget);
      expect(find.text('Cliente Dos'), findsNothing);
    });

    testWidgets('con estado inicial abre en la pestaña de ese estado', (
      tester,
    ) async {
      showReady(mixed);

      await pumpPage(tester, manager, initialStatus: OrderStatus.confirmed);

      expect(find.text('Cliente Dos'), findsOneWidget);
      expect(find.text('Cliente Uno'), findsNothing);
    });

    testWidgets('un estado que no tiene pestaña abre en Nuevos', (
      tester,
    ) async {
      showReady(mixed);

      await pumpPage(tester, manager, initialStatus: OrderStatus.cancelled);

      expect(find.text('Cliente Uno'), findsOneWidget);
      expect(find.text('Cliente Dos'), findsNothing);
    });
  });

  group('estados de la pantalla', () {
    testWidgets('antes de elegir sucursal el encargado no ve nada', (
      tester,
    ) async {
      await pumpPage(tester, manager);

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('Sin pedidos'), findsNothing);
      expect(find.byType(ManagerOrderCard), findsNothing);
    });

    testWidgets('muestra el indicador mientras carga', (tester) async {
      orders.emit(
        const ManagerOrdersState(status: ManagerOrdersStatus.loading),
      );

      await pumpPage(tester, manager);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('si falla, muestra el error y Reintentar vuelve a escuchar', (
      tester,
    ) async {
      orders.emit(
        const ManagerOrdersState(
          status: ManagerOrdersStatus.failure,
          errorMessage: 'No se pudo cargar.',
        ),
      );
      await pumpPage(tester, manager);

      expect(find.text('No se pudo cargar.'), findsOneWidget);

      await tester.tap(find.text('Reintentar'));
      await tester.pump();

      verify(() => ordersCubit.startWatching('b1')).called(2);
    });

    testWidgets('una falla sin mensaje muestra el texto genérico', (
      tester,
    ) async {
      orders.emit(
        const ManagerOrdersState(status: ManagerOrdersStatus.failure),
      );

      await pumpPage(tester, manager);

      expect(find.text('Ha ocurrido un error inesperado.'), findsOneWidget);
    });

    testWidgets('sin pedidos muestra el estado vacío', (tester) async {
      showReady(const []);

      await pumpPage(tester, manager);

      expect(find.text('Sin pedidos'), findsOneWidget);
      expect(find.byType(ManagerOrderCard), findsNothing);
    });

    testWidgets('cada pestaña muestra solo los pedidos de su estado', (
      tester,
    ) async {
      showReady([
        _order(1, 'Cliente Uno', OrderStatus.pendingPayment, _cash),
        _order(2, 'Cliente Dos', OrderStatus.pendingPayment, _cash),
        _order(3, 'Cliente Tres', OrderStatus.confirmed, _cash),
      ]);

      await pumpPage(tester, manager);

      expect(find.byType(ManagerOrderCard), findsNWidgets(2));
      expect(find.text('Cliente Tres'), findsNothing);
    });
  });

  group('cambio de pestaña', () {
    testWidgets('Confirmados muestra los pedidos confirmados', (tester) async {
      showReady([
        _order(1, 'Cliente Uno', OrderStatus.pendingPayment, _cash),
        _order(2, 'Cliente Dos', OrderStatus.confirmed, _cash),
      ]);
      await pumpPage(tester, manager);

      await tester.tap(find.text('Confirmados'));
      await settle(tester);

      expect(find.text('Cliente Dos'), findsOneWidget);
      expect(find.text('Cliente Uno'), findsNothing);
    });

    testWidgets('una pestaña sin pedidos muestra el estado vacío', (
      tester,
    ) async {
      showReady([_order(1, 'Cliente Uno', OrderStatus.pendingPayment, _cash)]);
      await pumpPage(tester, manager);

      await tester.tap(find.text('En Camino'));
      await settle(tester);

      expect(find.text('Sin pedidos'), findsOneWidget);
      expect(find.text('Cliente Uno'), findsNothing);
    });
  });

  group('botones de la tarjeta', () {
    testWidgets('un pedido en efectivo por aceptar ofrece Aceptar y Cancelar', (
      tester,
    ) async {
      showReady([_order(1, 'Cliente Uno', OrderStatus.pendingPayment, _cash)]);

      await pumpPage(tester, manager);

      expect(_inCard('Cliente Uno', find.text('Por aceptar')), findsOneWidget);
      expect(
        _inCard('Cliente Uno', find.text('Aceptar pedido')),
        findsOneWidget,
      );
      expect(_inCard('Cliente Uno', find.text('Cancelar')), findsOneWidget);
    });

    testWidgets(
      'un pedido con tarjeta espera el pago y no se acepta ni cancela',
      (tester) async {
        showReady([
          _order(1, 'Cliente Uno', OrderStatus.pendingPayment, _card),
        ]);

        await pumpPage(tester, manager);

        expect(
          _inCard('Cliente Uno', find.text('Esperando pago')),
          findsOneWidget,
        );
        expect(
          _inCard('Cliente Uno', find.text('Esperando el pago del cliente')),
          findsOneWidget,
        );
        expect(
          _inCard('Cliente Uno', find.text('Aceptar pedido')),
          findsNothing,
        );
        expect(_inCard('Cliente Uno', find.text('Cancelar')), findsNothing);
      },
    );

    testWidgets('Aceptar pedido confirma ese pedido', (tester) async {
      showReady([_order(1, 'Cliente Uno', OrderStatus.pendingPayment, _cash)]);
      await pumpPage(tester, manager);

      await tester.tap(find.text('Aceptar pedido'));
      await tester.pump();

      verify(() => ordersCubit.confirmOrder(_id(1))).called(1);
    });

    testWidgets('un pedido confirmado en efectivo ofrece Asignar y Cancelar', (
      tester,
    ) async {
      showReady([_order(1, 'Cliente Uno', OrderStatus.confirmed, _cash)]);

      await pumpPage(tester, manager, initialStatus: OrderStatus.confirmed);

      expect(
        _inCard('Cliente Uno', find.text('Asignar y Preparar')),
        findsOneWidget,
      );
      expect(_inCard('Cliente Uno', find.text('Cancelar')), findsOneWidget);
    });

    testWidgets(
      'un pedido confirmado con tarjeta se asigna pero no se cancela',
      (tester) async {
        showReady([_order(1, 'Cliente Uno', OrderStatus.confirmed, _card)]);

        await pumpPage(tester, manager, initialStatus: OrderStatus.confirmed);

        expect(
          _inCard('Cliente Uno', find.text('Asignar y Preparar')),
          findsOneWidget,
        );
        expect(_inCard('Cliente Uno', find.text('Cancelar')), findsNothing);
      },
    );

    testWidgets('un pedido en preparación en efectivo solo se puede cancelar', (
      tester,
    ) async {
      showReady([_order(1, 'Cliente Uno', OrderStatus.preparing, _cash)]);

      await pumpPage(tester, manager, initialStatus: OrderStatus.preparing);

      expect(_inCard('Cliente Uno', find.text('Cancelar')), findsOneWidget);
      expect(_inCard('Cliente Uno', find.text('Aceptar pedido')), findsNothing);
      expect(
        _inCard('Cliente Uno', find.text('Asignar y Preparar')),
        findsNothing,
      );
    });

    testWidgets('un pedido entregado no tiene acciones', (tester) async {
      showReady([_order(1, 'Cliente Uno', OrderStatus.delivered, _cash)]);

      await pumpPage(tester, manager, initialStatus: OrderStatus.delivered);

      expect(_inCard('Cliente Uno', find.text('Cancelar')), findsNothing);
      expect(_inCard('Cliente Uno', find.text('Aceptar pedido')), findsNothing);
      expect(
        _inCard('Cliente Uno', find.text('Asignar y Preparar')),
        findsNothing,
      );
    });

    testWidgets(
      'con una acción en curso, esa tarjeta muestra progreso y las otras no actúan',
      (tester) async {
        showReady([
          _order(1, 'Cliente Uno', OrderStatus.pendingPayment, _cash),
          _order(2, 'Cliente Dos', OrderStatus.pendingPayment, _cash),
        ], processingOrderId: _id(1));
        await pumpPage(tester, manager);

        expect(
          _inCard('Cliente Uno', find.byType(LinearProgressIndicator)),
          findsOneWidget,
        );
        expect(
          _inCard('Cliente Uno', find.text('Aceptar pedido')),
          findsNothing,
        );

        await tester.tap(_inCard('Cliente Dos', find.text('Aceptar pedido')));
        await tester.pump();

        verifyNever(() => ordersCubit.confirmOrder(any()));
      },
    );
  });

  group('cancelar un pedido', () {
    final cashOrder = [
      _order(1, 'Cliente Uno', OrderStatus.pendingPayment, _cash),
    ];

    testWidgets(
      'pide un motivo y envía la cancelación con su nota sin espacios',
      (tester) async {
        showReady(cashOrder);
        await pumpPage(tester, manager);

        await tester.tap(find.text('Cancelar'));
        await settle(tester);

        expect(cancelDialog, findsOneWidget);
        expect(tester.widget<FilledButton>(cancelConfirm).onPressed, isNull);

        await tester.tap(find.byType(ChoiceChip).first);
        await tester.pump();
        expect(tester.widget<FilledButton>(cancelConfirm).onPressed, isNotNull);

        await tester.enterText(cancelNote, '  Cliente no contesta  ');
        await tester.tap(cancelConfirm);
        await settle(tester);

        verify(
          () => ordersCubit.cancelOrder(
            orderId: _id(1),
            reason: CancellationReason.values.first,
            note: 'Cliente no contesta',
          ),
        ).called(1);
        expect(cancelDialog, findsNothing);
      },
    );

    testWidgets('sin nota envía la cancelación con la nota vacía', (
      tester,
    ) async {
      showReady(cashOrder);
      await pumpPage(tester, manager);

      await tester.tap(find.text('Cancelar'));
      await settle(tester);
      await tester.tap(find.byType(ChoiceChip).first);
      await tester.pump();
      await tester.tap(cancelConfirm);
      await settle(tester);

      verify(
        () => ordersCubit.cancelOrder(
          orderId: _id(1),
          reason: CancellationReason.values.first,
          note: null,
        ),
      ).called(1);
    });

    testWidgets('Volver cierra el diálogo y no cancela nada', (tester) async {
      showReady(cashOrder);
      await pumpPage(tester, manager);

      await tester.tap(find.text('Cancelar'));
      await settle(tester);
      await tester.tap(find.text('Volver'));
      await settle(tester);

      expect(cancelDialog, findsNothing);
      verifyNever(
        () => ordersCubit.cancelOrder(
          orderId: any(named: 'orderId'),
          reason: any(named: 'reason'),
          note: any(named: 'note'),
        ),
      );
    });
  });

  group('asignar repartidor', () {
    final confirmedOrder = [
      _order(1, 'Cliente Uno', OrderStatus.confirmed, _cash),
    ];

    Future<void> openSheet(WidgetTester tester) async {
      showReady(confirmedOrder);
      await pumpPage(tester, manager, initialStatus: OrderStatus.confirmed);
      await tester.tap(find.text('Asignar y Preparar'));
      await settle(tester);
    }

    testWidgets(
      'abre la hoja, pide los repartidores y no deja asignar sin elegir',
      (tester) async {
        await openSheet(tester);

        expect(sheet, findsOneWidget);
        expect(find.text('Asignar Repartidor'), findsOneWidget);
        verify(() => driversCubit.load(requester: manager)).called(1);
        expect(tester.widget<FilledButton>(sheetConfirm).onPressed, isNull);
      },
    );

    testWidgets(
      'al elegir un repartidor y confirmar, asigna y prepara el pedido',
      (tester) async {
        await openSheet(tester);
        drivers.emit(DriversState.loaded([courier]));
        await tester.pump();

        await tester.tap(find.textContaining('Ana Pérez'));
        await tester.pump();
        expect(tester.widget<FilledButton>(sheetConfirm).onPressed, isNotNull);

        await tester.tap(sheetConfirm);
        await settle(tester);

        verify(
          () => ordersCubit.assignDriverAndPrepare(
            orderId: _id(1),
            driverId: 'd1',
          ),
        ).called(1);
        expect(sheet, findsNothing);
      },
    );

    testWidgets('sin repartidores disponibles lo avisa', (tester) async {
      await openSheet(tester);

      drivers.emit(const DriversState.loaded([]));
      await tester.pump();

      expect(find.text('No hay repartidores disponibles'), findsOneWidget);
      expect(tester.widget<FilledButton>(sheetConfirm).onPressed, isNull);
    });

    testWidgets('si falla la carga de repartidores muestra el error', (
      tester,
    ) async {
      await openSheet(tester);

      drivers.emit(const DriversState.error('No se pudieron cargar.'));
      await tester.pump();

      expect(find.text('No se pudieron cargar.'), findsOneWidget);
    });
    testWidgets('un repartidor sin segundo apellido no muestra "null"', (
      tester,
    ) async {
      await openSheet(tester);

      drivers.emit(DriversState.loaded([courier]));
      await tester.pump();

      expect(find.text('Ana Pérez'), findsOneWidget);
      expect(find.textContaining('null'), findsNothing);
    });

    testWidgets(
      'un repartidor con segundo apellido muestra el nombre completo',
      (tester) async {
        await openSheet(tester);

        drivers.emit(
          DriversState.loaded([
            courier.copyWith(
              profile: buildUserProfile(maternalLastName: 'Gómez'),
            ),
          ]),
        );
        await tester.pump();

        expect(find.text('Ana Pérez Gómez'), findsOneWidget);
      },
    );
  });

  group('admin', () {
    testWidgets(
      'con sucursales, el selector las lista y al elegir una escucha sus pedidos',
      (tester) async {
        branches.emit(
          BranchState(
            branches: [
              _branch('b1', 'Sucursal A'),
              _branch('b2', 'Sucursal B'),
            ],
          ),
        );
        await pumpPage(tester, admin);

        await tester.tap(find.byType(DropdownButtonFormField<String>));
        await settle(tester);
        await tester.tap(find.text('Sucursal B').last);
        await settle(tester);

        verify(() => ordersCubit.startWatching('b2')).called(1);
      },
    );

    testWidgets(
      'mientras cargan las sucursales muestra una barra de progreso',
      (tester) async {
        branches.emit(const BranchState(isLoading: true));

        await pumpPage(tester, admin);

        expect(find.byType(LinearProgressIndicator), findsOneWidget);
        expect(find.byType(DropdownButtonFormField<String>), findsNothing);
      },
    );

    testWidgets('sin sucursales registradas lo avisa', (tester) async {
      await pumpPage(tester, admin);

      expect(find.text('No hay sucursales registradas.'), findsOneWidget);
    });
  });

  group('avisos y actualización', () {
    testWidgets(
      'un error con la lista cargada se avisa y no tapa los pedidos',
      (tester) async {
        final list = [
          _order(1, 'Cliente Uno', OrderStatus.pendingPayment, _cash),
        ];
        showReady(list);
        await pumpPage(tester, manager);

        showReady(list, errorMessage: 'Sin conexión.');
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        expect(find.byType(SnackBar), findsOneWidget);
        expect(find.text('Sin conexión.'), findsOneWidget);
        expect(find.text('Cliente Uno'), findsOneWidget);
      },
    );

    testWidgets('una falla sin datos se muestra en pantalla y no como aviso', (
      tester,
    ) async {
      await pumpPage(tester, manager);

      orders.emit(
        const ManagerOrdersState(
          status: ManagerOrdersStatus.failure,
          errorMessage: 'No se pudo cargar.',
        ),
      );
      await tester.pump();

      expect(find.byType(SnackBar), findsNothing);
      expect(find.text('No se pudo cargar.'), findsOneWidget);
    });

    testWidgets('deslizar hacia abajo vuelve a escuchar la sucursal', (
      tester,
    ) async {
      showReady([_order(1, 'Cliente Uno', OrderStatus.pendingPayment, _cash)]);
      await pumpPage(tester, manager);

      await tester.drag(find.byType(ListView).first, const Offset(0, 700));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));

      verify(() => ordersCubit.startWatching('b1')).called(2);
    });
  });
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/theme/app_colors_extension.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_state.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/users_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/users_state.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/pages/users_page.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/widgets/user_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/cubit_driver.dart';
import '../../../../helpers/fakes.dart';

class _MockUsersCubit extends Mock implements UsersCubit {}

class _MockBranchCubit extends Mock implements BranchCubit {}

void main() {
  late _MockUsersCubit usersCubit;
  late _MockBranchCubit branchCubit;
  late CubitDriver<UsersState> usersDriver;
  late CubitDriver<BranchState> branchDriver;

  final admin = buildAppUser(id: 'a1', role: UserRole.admin);
  final manager = buildAppUser(
    id: 'm1',
    role: UserRole.manager,
    branchId: 'b1',
  );
  final otherManager = buildAppUser(
    id: 'm2',
    role: UserRole.manager,
    branchId: 'b1',
  );
  final courier = buildAppUser(
    id: 'd1',
    role: UserRole.deliveryPerson,
    branchId: 'b1',
  );
  final customer = buildAppUser(id: 'c1');

  const searchHint = 'Buscar por nombre o correo...';

  // RoleBadge (dentro de UserCard) exige la extensión de colores.
  final theme = ThemeData(
    extensions: const <ThemeExtension<dynamic>>[
      AppColorsExtension(logistics: Color(0xFF2196F3)),
    ],
  );

  setUpAll(() {
    registerFallbackValue(buildAppUser());
    registerFallbackValue(UserRole.customer);
  });

  setUp(() {
    usersCubit = _MockUsersCubit();
    branchCubit = _MockBranchCubit();
    usersDriver = CubitDriver(usersCubit, const UsersState());
    branchDriver = CubitDriver(branchCubit, const BranchState());

    when(() => usersCubit.loadUsers(any())).thenAnswer((_) async {});
    when(() => usersCubit.loadCustomers(any())).thenAnswer((_) async {});
    when(
      () => usersCubit.loadDeliveryPersons(
        currentUser: any(named: 'currentUser'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => usersCubit.searchUsers(
        currentUser: any(named: 'currentUser'),
        query: any(named: 'query'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => usersCubit.changeUserStatus(
        currentUser: any(named: 'currentUser'),
        targetUserId: any(named: 'targetUserId'),
        activate: any(named: 'activate'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => usersCubit.changeRole(
        currentUser: any(named: 'currentUser'),
        targetUserId: any(named: 'targetUserId'),
        newRole: any(named: 'newRole'),
        assignedBranchId: any(named: 'assignedBranchId'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => usersCubit.deactivateCustomer(
        currentUser: any(named: 'currentUser'),
        target: any(named: 'target'),
        reason: any(named: 'reason'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    await usersDriver.dispose();
    await branchDriver.dispose();
  });

  Future<void> pumpPage(WidgetTester tester, AppUser user) {
    return tester.pumpWidget(
      MaterialApp(
        theme: theme,
        home: Scaffold(
          body: MultiBlocProvider(
            providers: [
              BlocProvider<UsersCubit>.value(value: usersCubit),
              BlocProvider<BranchCubit>.value(value: branchCubit),
            ],
            child: UsersPage(currentUser: user),
          ),
        ),
      ),
    );
  }

  void show(List<AppUser> list, {String? processingUserId}) {
    usersDriver.emit(
      UsersState(users: list, processingUserId: processingUserId),
    );
  }

  final dialog = find.byType(AlertDialog);
  final dialogReasonField = find.descendant(
    of: dialog,
    matching: find.byType(TextField),
  );
  final dialogConfirm = find.descendant(
    of: dialog,
    matching: find.byType(FilledButton),
  );

  group('al abrir la pantalla', () {
    testWidgets('el admin carga todos los usuarios y ve las tres pestañas', (
      tester,
    ) async {
      await pumpPage(tester, admin);

      verify(() => usersCubit.loadUsers(admin)).called(1);
      verifyNever(() => usersCubit.loadCustomers(any()));
      expect(find.text('Todos'), findsOneWidget);
      expect(find.text('Repartidores'), findsOneWidget);
      expect(find.text('Clientes'), findsOneWidget);
    });

    testWidgets('el encargado carga clientes y no ve la pestaña Todos', (
      tester,
    ) async {
      await pumpPage(tester, manager);

      verify(() => usersCubit.loadCustomers(manager)).called(1);
      verifyNever(() => usersCubit.loadUsers(any()));
      expect(find.text('Todos'), findsNothing);
      expect(find.text('Repartidores'), findsOneWidget);
      expect(find.text('Clientes'), findsOneWidget);
    });

    testWidgets('el admin empieza en la pestaña Todos', (tester) async {
      await pumpPage(tester, admin);

      final controller = DefaultTabController.of(
        tester.element(find.byType(TabBar)),
      );
      expect(controller.index, 0);
    });

    testWidgets('el encargado empieza en Clientes, la lista que se carga', (
      tester,
    ) async {
      await pumpPage(tester, manager);

      final controller = DefaultTabController.of(
        tester.element(find.byType(TabBar)),
      );
      final tabs = tester.widgetList<Tab>(find.byType(Tab)).toList();
      expect(tabs[controller.index].text, 'Clientes');
    });

    testWidgets('las pestañas van en el orden Todos, Clientes, Repartidores', (
      tester,
    ) async {
      await pumpPage(tester, admin);

      final labels = tester
          .widgetList<Tab>(find.byType(Tab))
          .map((t) => t.text)
          .toList();
      expect(labels, ['Todos', 'Clientes', 'Repartidores']);
    });

    for (final user in [admin, manager]) {
      testWidgets('el ${user.role.name} ve la barra de búsqueda', (
        tester,
      ) async {
        await pumpPage(tester, user);

        expect(find.text(searchHint), findsOneWidget);
      });
    }

    testWidgets('quien no es personal no ve la barra de búsqueda', (
      tester,
    ) async {
      await pumpPage(tester, buildAppUser(id: 'c9'));

      expect(find.text(searchHint), findsNothing);
    });
  });

  group('pestañas', () {
    testWidgets('Repartidores carga los repartidores', (tester) async {
      show([customer]);
      await pumpPage(tester, admin);

      await tester.tap(find.text('Repartidores'));
      await tester.pumpAndSettle();

      verify(
        () => usersCubit.loadDeliveryPersons(currentUser: admin),
      ).called(1);
    });

    testWidgets('Clientes carga los clientes', (tester) async {
      show([customer]);
      await pumpPage(tester, admin);

      await tester.tap(find.text('Clientes'));
      await tester.pumpAndSettle();

      verify(() => usersCubit.loadCustomers(admin)).called(1);
    });

    testWidgets('volver a Todos recarga la lista completa', (tester) async {
      show([customer]);
      await pumpPage(tester, admin);

      await tester.tap(find.text('Repartidores'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Todos'));
      await tester.pumpAndSettle();

      verify(() => usersCubit.loadUsers(admin)).called(2);
    });
  });

  group('estados de la pantalla', () {
    testWidgets('muestra el indicador mientras carga la primera vez', (
      tester,
    ) async {
      usersDriver.emit(const UsersState(isLoading: true));

      await pumpPage(tester, admin);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('un error sin usuarios se muestra en pantalla', (tester) async {
      usersDriver.emit(const UsersState(errorMessage: 'No se pudo cargar.'));

      await pumpPage(tester, admin);

      expect(find.text('No se pudo cargar.'), findsOneWidget);
    });

    testWidgets('sin usuarios muestra el estado vacío', (tester) async {
      await pumpPage(tester, admin);

      expect(find.text('Sin usuarios'), findsOneWidget);
      expect(find.byType(UserCard), findsNothing);
    });

    testWidgets('con usuarios muestra una tarjeta por cada uno', (
      tester,
    ) async {
      show([customer, courier]);

      await pumpPage(tester, admin);

      expect(find.byType(UserCard), findsNWidgets(2));
      expect(find.text('Sin usuarios'), findsNothing);
    });

    testWidgets('al recargar conserva la lista y no muestra el indicador', (
      tester,
    ) async {
      usersDriver.emit(UsersState(users: [customer], isLoading: true));

      await pumpPage(tester, admin);

      expect(find.byType(UserCard), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    });

    testWidgets('un error nuevo se avisa en un SnackBar sin ocultar la lista', (
      tester,
    ) async {
      show([customer]);
      await pumpPage(tester, admin);

      usersDriver.emit(
        UsersState(users: [customer], errorMessage: 'Sin conexión.'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(SnackBar), findsOneWidget);
      expect(find.text('Sin conexión.'), findsOneWidget);
      expect(find.byType(UserCard), findsOneWidget);
    });
  });

  group('búsqueda', () {
    testWidgets('espera a que termine de escribir antes de buscar', (
      tester,
    ) async {
      await pumpPage(tester, admin);

      await tester.enterText(find.byType(TextField), 'ana');
      await tester.pump(const Duration(milliseconds: 900));

      verifyNever(
        () => usersCubit.searchUsers(
          currentUser: any(named: 'currentUser'),
          query: any(named: 'query'),
        ),
      );

      await tester.pump(const Duration(milliseconds: 200));

      verify(
        () => usersCubit.searchUsers(currentUser: admin, query: 'ana'),
      ).called(1);
    });

    testWidgets('si sigue escribiendo, solo busca el texto final', (
      tester,
    ) async {
      await pumpPage(tester, admin);

      await tester.enterText(find.byType(TextField), 'a');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.enterText(find.byType(TextField), 'ana');
      await tester.pump(const Duration(milliseconds: 1100));

      verify(
        () => usersCubit.searchUsers(currentUser: admin, query: 'ana'),
      ).called(1);
      verifyNever(
        () => usersCubit.searchUsers(
          currentUser: any(named: 'currentUser'),
          query: 'a',
        ),
      );
    });

    testWidgets('el botón de limpiar envía una búsqueda vacía', (tester) async {
      await pumpPage(tester, admin);
      await tester.enterText(find.byType(TextField), 'ana');
      await tester.pump(const Duration(milliseconds: 1100));

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pump(const Duration(milliseconds: 1100));

      verify(
        () => usersCubit.searchUsers(currentUser: admin, query: ''),
      ).called(1);
    });
  });

  group('acciones desde las tarjetas', () {
    testWidgets('el interruptor del admin desactiva al usuario', (
      tester,
    ) async {
      show([customer]);
      await pumpPage(tester, admin);

      await tester.tap(find.byType(Switch));
      await tester.pump();

      verify(
        () => usersCubit.changeUserStatus(
          currentUser: admin,
          targetUserId: 'c1',
          activate: false,
        ),
      ).called(1);
    });

    testWidgets('el menú de rol del admin cambia el rol', (tester) async {
      show([otherManager]);
      await pumpPage(tester, admin);

      await tester.tap(find.byTooltip('Cambiar Rol'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Hacer Admin'));
      await tester.pumpAndSettle();

      verify(
        () => usersCubit.changeRole(
          currentUser: admin,
          targetUserId: 'm2',
          newRole: UserRole.admin,
          assignedBranchId: null,
        ),
      ).called(1);
    });

    testWidgets('el encargado desactiva a un cliente con su motivo', (
      tester,
    ) async {
      show([customer]);
      await pumpPage(tester, manager);

      await tester.tap(find.text('Desactivar'));
      await tester.pumpAndSettle();
      await tester.enterText(dialogReasonField, 'Cancela sin avisar');
      await tester.pump();
      await tester.tap(dialogConfirm);
      await tester.pumpAndSettle();

      verify(
        () => usersCubit.deactivateCustomer(
          currentUser: manager,
          target: customer,
          reason: 'Cancela sin avisar',
        ),
      ).called(1);
    });

    testWidgets('solo la tarjeta que se procesa muestra el indicador', (
      tester,
    ) async {
      show([customer, courier], processingUserId: 'c1');

      await pumpPage(tester, admin);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.byType(Switch), findsOneWidget);
    });
  });

  group('refrescar', () {
    testWidgets('el admin recarga todos los usuarios al deslizar', (
      tester,
    ) async {
      show([customer]);
      await pumpPage(tester, admin);

      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();

      verify(() => usersCubit.loadUsers(admin)).called(2);
    });

    testWidgets('el encargado recarga sus clientes al deslizar', (
      tester,
    ) async {
      show([customer]);
      await pumpPage(tester, manager);

      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 300),
        1000,
      );
      await tester.pumpAndSettle();

      verify(() => usersCubit.loadCustomers(manager)).called(2);
    });
  });
}

import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/services/contact_service.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/driver_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/driver_orders_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/pages/driver_dashboard_page.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockDriverOrdersCubit cubit;
  late MockAuthCubit auth;
  late StreamController<DriverOrdersState> states;

  const ready = DriverOrdersState(status: DriverOrdersStatus.ready);

  setUp(() {
    cubit = MockDriverOrdersCubit();
    auth = MockAuthCubit();
    states = StreamController<DriverOrdersState>.broadcast();

    final user = buildUserWithRole(UserRole.values.first);
    when(() => user.id).thenReturn('d-1');
    when(() => auth.state).thenReturn(AuthState.authenticated(user));
    when(() => auth.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.state).thenReturn(ready);
    when(() => cubit.stream).thenAnswer((_) => states.stream);

    sl.registerSingleton<ContactService>(MockContactService());
  });

  tearDown(() async {
    await states.close();
    await sl.reset();
  });

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: auth),
          BlocProvider<DriverOrdersCubit>.value(value: cubit),
        ],
        child: const MaterialApp(home: DriverDashboardPage()),
      ),
    );
    await settle(tester);
  }

  testWidgets('empieza a observar y muestra los pedidos', (tester) async {
    await pumpPage(tester);

    expect(find.text('Mis Pedidos'), findsOneWidget);
    expect(find.text('Sin pedidos por recoger'), findsOneWidget);
    verify(() => cubit.startWatching('d-1')).called(1);
  });

  testWidgets('muestra el indicador de carga', (tester) async {
    when(() => cubit.state).thenReturn(
      const DriverOrdersState(status: DriverOrdersStatus.loading),
    );
    await pumpPage(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('si falla permite reintentar', (tester) async {
    when(() => cubit.state).thenReturn(
      const DriverOrdersState(
        status: DriverOrdersStatus.failure,
        errorMessage: 'Sin conexión',
      ),
    );
    await pumpPage(tester);
    clearInteractions(cubit);

    await tester.tap(find.text('Reintentar'));

    verify(() => cubit.startWatching('d-1')).called(1);
  });

  testWidgets('un error con datos solo avisa', (tester) async {
    await pumpPage(tester);

    states.add(ready.copyWith(errorMessage: 'No se pudo'));
    await settle(tester);

    expect(find.text('No se pudo'), findsOneWidget);
    expect(find.text('Sin pedidos por recoger'), findsOneWidget);
  });

  testWidgets('al deslizar vuelve a observar', (tester) async {
    await pumpPage(tester);
    clearInteractions(cubit);

    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 500),
      1000,
    );
    await settle(tester);
    await tester.pump(const Duration(seconds: 1));

    verify(() => cubit.startWatching('d-1')).called(1);
  });
}
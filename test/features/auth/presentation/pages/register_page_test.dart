import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_state.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/pages/register_page.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/router/auth_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthCubit auth;
  late StreamController<AuthState> states;

  setUp(() {
    auth = MockAuthCubit();
    states = StreamController<AuthState>.broadcast();

    when(() => auth.state).thenReturn(const AuthState.unauthenticated());
    when(() => auth.stream).thenAnswer((_) => states.stream);
    when(
      () => auth.register(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async {});
  });

  tearDown(() => states.close());

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const RegisterPage()),
        GoRoute(
          path: '/login',
          name: AuthRoutes.loginName,
          builder: (_, _) => const Scaffold(body: Text('LOGIN')),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<AuthCubit>.value(
        value: auth,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await settle(tester);
  }

  Future<void> fill(
    WidgetTester tester, {
    String password = 'Secreta1!',
    String confirm = 'Secreta1!',
  }) async {
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'ana@correo.com');
    await tester.enterText(fields.at(1), password);
    await tester.enterText(fields.at(2), confirm);
  }

  Future<void> submit(WidgetTester tester) async {
    await tester.tap(find.text('Registrarme'));
    await settle(tester);
  }

  void verifyNoRegister() => verifyNever(
    () => auth.register(
      email: any(named: 'email'),
      password: any(named: 'password'),
    ),
  );

  testWidgets('campos vacíos no registran', (tester) async {
    await pumpPage(tester);
    await submit(tester);

    expect(find.text('Ingresa un correo electrónico'), findsOneWidget);
    expect(find.text('Por favor ingresa tu contraseña'), findsOneWidget);
    expect(find.text('Por favor confirma tu contraseña'), findsOneWidget);
    verifyNoRegister();
  });

  testWidgets('exige una contraseña segura', (tester) async {
    await pumpPage(tester);
    await fill(tester, password: 'abc123', confirm: 'abc123');
    await submit(tester);

    expect(find.text('Debe contener una letra mayúscula'), findsOneWidget);
    verifyNoRegister();
  });

  testWidgets('las contraseñas deben coincidir', (tester) async {
    await pumpPage(tester);
    await fill(tester, confirm: 'Otra1234!');
    await submit(tester);

    expect(find.text('Las contraseñas no coinciden'), findsOneWidget);
    verifyNoRegister();
  });

  testWidgets('exige aceptar los términos', (tester) async {
    await pumpPage(tester);
    await fill(tester);
    await submit(tester);

    expect(
      find.text('Debes aceptar los términos y condiciones'),
      findsOneWidget,
    );
    verifyNoRegister();
  });

  testWidgets('con todo correcto registra', (tester) async {
    await pumpPage(tester);
    await fill(tester);
    await tester.tap(find.byType(Checkbox));
    await submit(tester);

    verify(
      () => auth.register(email: 'ana@correo.com', password: 'Secreta1!'),
    ).called(1);
  });

  testWidgets('mientras carga oculta el botón', (tester) async {
    when(() => auth.state).thenReturn(const AuthState.loading());
    await pumpPage(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Registrarme'), findsNothing);
  });

  testWidgets('muestra el error del registro', (tester) async {
    await pumpPage(tester);

    states.add(const AuthState.error('Correo ya registrado'));
    await settle(tester);

    expect(find.text('Correo ya registrado'), findsOneWidget);
  });

  testWidgets('al pedir confirmación avisa y va al login', (tester) async {
    await pumpPage(tester);

    states.add(const AuthState.emailConfirmationPending());
    await settle(tester);

    expect(find.text('LOGIN'), findsOneWidget);
    expect(
      find.textContaining('Te enviamos un correo de confirmación'),
      findsOneWidget,
    );
  });
}
import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/utils/validators.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_state.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/pages/login_page.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/router/auth_routes.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/widgets/social_auth_button.dart';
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
    when(() => auth.login(any(), any())).thenAnswer((_) async {});
    when(() => auth.signInWithGoogle()).thenAnswer((_) async {});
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
        GoRoute(path: '/', builder: (_, _) => const LoginPage()),
        GoRoute(
          path: '/registro',
          name: AuthRoutes.registerName,
          builder: (_, _) => const Text('REGISTRO'),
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

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  testWidgets('campos vacíos no inician sesión', (tester) async {
    await pumpPage(tester);
    await tap(tester, find.text('Iniciar sesión'));

    expect(find.text('Ingresa un correo electrónico'), findsOneWidget);
    expect(find.text('Por favor ingresa tu contraseña'), findsOneWidget);
    verifyNever(() => auth.login(any(), any()));
  });

  testWidgets('correo mal escrito muestra el error', (tester) async {
    await pumpPage(tester);
    await tester.enterText(find.byType(TextFormField).at(0), 'ana');
    await tap(tester, find.text('Iniciar sesión'));

    expect(find.text('Formato de correo inválido'), findsOneWidget);
  });

  testWidgets('datos válidos inician sesión', (tester) async {
    await pumpPage(tester);
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'ana@correo.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'Secreta1!');
    await tap(tester, find.text('Iniciar sesión'));

    verify(() => auth.login('ana@correo.com', 'Secreta1!')).called(1);
  });

  testWidgets('mientras carga oculta el botón', (tester) async {
    when(() => auth.state).thenReturn(const AuthState.loading());
    await pumpPage(tester);
    await tap(tester, find.byType(SocialAuthButton));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('Iniciar sesión'), findsNothing);
    verifyNever(() => auth.signInWithGoogle());
  });

  testWidgets('muestra el error de sesión', (tester) async {
    await pumpPage(tester);

    states.add(const AuthState.error('Credenciales incorrectas'));
    await settle(tester);

    expect(find.text('Credenciales incorrectas'), findsOneWidget);
  });

  testWidgets('el botón de Google inicia sesión', (tester) async {
    await pumpPage(tester);
    await tap(tester, find.byType(SocialAuthButton));

    verify(() => auth.signInWithGoogle()).called(1);
  });

  testWidgets('lleva al registro', (tester) async {
    await pumpPage(tester);
    await tap(tester, find.text('Regístrate con tu correo electrónico'));

    expect(find.text('REGISTRO'), findsOneWidget);
  });

  test('acepta correos con + y dominios largos', () {
    expect(Validators.email('ana+compras@tienda.online'), isNull);
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/pages/welcome_page.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/router/auth_routes.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, _) => const WelcomePage()),
        GoRoute(
          path: '/registro',
          name: AuthRoutes.registerName,
          builder: (_, _) => const Text('REGISTRO'),
        ),
        GoRoute(
          path: '/login',
          name: AuthRoutes.loginName,
          builder: (_, _) => const Text('LOGIN'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();
  }

  testWidgets('muestra la marca', (tester) async {
    await pumpPage(tester);

    expect(find.text('Fruti\nExpress'), findsOneWidget);
  });

  testWidgets('lleva al registro', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Regístrate con email'));
    await tester.pumpAndSettle();

    expect(find.text('REGISTRO'), findsOneWidget);
  });

  testWidgets('lleva al inicio de sesión', (tester) async {
    await pumpPage(tester);
    await tester.tap(find.text('Inicia Sesión'));
    await tester.pumpAndSettle();

    expect(find.text('LOGIN'), findsOneWidget);
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/enums/payment_method_type.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/features/customer_home/presentation/router/customer_shell_routes.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/pages/order_successful_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/fakes.dart';

// Un id como los reales (UUID): la pantalla muestra solo los primeros 8.
const _orderId = 'abcdef12-3456-7890-abcd-ef1234567890';

void main() {
  Future<void> pumpPage(WidgetTester tester, Order order) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => OrderSuccessfulPage(order: order),
        ),
        GoRoute(
          path: '/tienda',
          name: CustomerShellRoutes.homeName,
          builder: (_, __) =>
              const Scaffold(body: Text('pantalla de la tienda')),
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    // La entrada animada dura menos de un segundo y termina sola.
    await tester.pumpAndSettle();
  }

  testWidgets(
    'muestra el número de orden con los primeros 8 caracteres en mayúsculas',
    (tester) async {
      await pumpPage(tester, buildOrder(id: _orderId));

      expect(find.text('Número de Orden'), findsOneWidget);
      expect(find.text('#ABCDEF12'), findsOneWidget);
    },
  );

  testWidgets('muestra el total del pedido', (tester) async {
    await pumpPage(tester, buildOrder(id: _orderId, total: 8500));

    expect(find.text(8500.toCurrencyFormat), findsOneWidget);
  });

  testWidgets('cada pedido muestra su propio total y número', (tester) async {
    await pumpPage(
      tester,
      buildOrder(id: 'zzzzzzzz-0000-0000-0000-000000000000', total: 12300),
    );

    expect(find.text('#ZZZZZZZZ'), findsOneWidget);
    expect(find.text(12300.toCurrencyFormat), findsOneWidget);
    expect(find.text('#ABCDEF12'), findsNothing);
  });

  testWidgets('Volver a la Tienda abre la pantalla de inicio del cliente', (
    tester,
  ) async {
    await pumpPage(tester, buildOrder(id: _orderId));

    await tester.tap(find.text('Volver a la Tienda'));
    await tester.pumpAndSettle();

    expect(find.text('pantalla de la tienda'), findsOneWidget);
    expect(find.text('Número de Orden'), findsNothing);
  });

  testWidgets(
    'al terminar la animación el botón se puede tocar y no queda nada pendiente',
    (tester) async {
      await pumpPage(tester, buildOrder(id: _orderId));

      expect(tester.hasRunningAnimations, isFalse);
      expect(tester.takeException(), isNull);
      expect(
        tester
            .widget<ElevatedButton>(
              find.widgetWithText(ElevatedButton, 'Volver a la Tienda'),
            )
            .onPressed,
        isNotNull,
      );
    },
  );

  group('textos según la forma de pago', () {
    testWidgets(
      'en efectivo avisa que falta que la sucursal lo acepte y que se paga al recibir',
      (tester) async {
        await pumpPage(
          tester,
          buildOrder(
            id: _orderId,
          ).copyWith(paymentMethod: PaymentMethodType.cashOnDelivery),
        );

        expect(find.text('¡Pedido Recibido!'), findsOneWidget);
        expect(
          find.text(
            'Tu pedido está esperando que la sucursal lo acepte. '
            'Pagarás al recibirlo.',
          ),
          findsOneWidget,
        );
        expect(find.text('Total a pagar:'), findsOneWidget);
        expect(find.text('¡Pedido Confirmado!'), findsNothing);
        expect(find.text('Total pagado:'), findsNothing);
        expect(find.textContaining('preparándolo'), findsNothing);
      },
    );

    testWidgets('con tarjeta confirma el pedido y el pago', (tester) async {
      await pumpPage(
        tester,
        buildOrder(
          id: _orderId,
        ).copyWith(paymentMethod: PaymentMethodType.mercadoPago),
      );

      expect(find.text('¡Pedido Confirmado!'), findsOneWidget);
      expect(find.textContaining('preparándolo'), findsOneWidget);
      expect(find.text('Total pagado:'), findsOneWidget);
      expect(find.text('¡Pedido Recibido!'), findsNothing);
      expect(find.text('Total a pagar:'), findsNothing);
    });

    testWidgets('sin forma de pago no promete nada que no sepa', (
      tester,
    ) async {
      await pumpPage(tester, buildOrder(id: _orderId));

      expect(find.text('¡Pedido Recibido!'), findsOneWidget);
      expect(
        find.text('Hemos recibido tu pedido de Fruti Express.'),
        findsOneWidget,
      );
      expect(find.text('Total:'), findsOneWidget);
      expect(find.text('Total pagado:'), findsNothing);
      expect(find.text('Total a pagar:'), findsNothing);
      expect(find.textContaining('preparándolo'), findsNothing);
      expect(find.textContaining('Pagarás'), findsNothing);
    });
  });
}

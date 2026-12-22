import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order_preview.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/router/order_routes.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/cubits/card_payment_cubit.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/cubits/card_payment_state.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/pages/card_payment_page.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/widgets/swipe_to_pay_button.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mercadopago_sdk_flutter/mercadopago_sdk_flutter.dart'
    show CardNumberField, ExpirationDateField, SecurityCodeField;
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/cubit_driver.dart';
import '../../../../helpers/fakes.dart';

class _MockCardPaymentCubit extends Mock implements CardPaymentCubit {}

class _MockCartCubit extends Mock implements CartCubit {}

const _secureChannel = MethodChannel('fruti_express/secure_screen');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockCardPaymentCubit cardCubit;
  late _MockCartCubit cartCubit;
  late CubitDriver<CardPaymentState> card;
  late CubitDriver<CartState> cart;
  late List<MethodCall> secureCalls;
  late GoRouter router;

  final order = buildOrder(id: 'o1-000000000000', total: 9500);

  setUp(() async {
    cardCubit = _MockCardPaymentCubit();
    cartCubit = _MockCartCubit();
    card = CubitDriver(cardCubit, const CardPaymentState.initial());
    cart = CubitDriver(
      cartCubit,
      const CartState(
        orderPreview: OrderPreview(
          subtotal: 9500,
          shippingCost: 0,
          discount: 0,
          total: 9500,
        ),
      ),
    );
    when(() => cardCubit.abandon(any())).thenAnswer((_) async {});
    when(() => cartCubit.clearCart()).thenAnswer((_) async {});

    // La pantalla pide su cubit al localizador de dependencias.
    await sl.reset();
    sl.registerFactory<CardPaymentCubit>(() => cardCubit);

    // Se intercepta el canal que protege la pantalla (capturas, vista previa).
    secureCalls = [];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_secureChannel, (call) async {
          secureCalls.add(call);
          return null;
        });
  });

  tearDown(() async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_secureChannel, null);
    await sl.reset();
    await card.dispose();
    await cart.dispose();
  });

  // Hay indicadores que no terminan de animarse: se avanza un tiempo fijo.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  /// Abre la pantalla de tarjeta encima de una pantalla de inicio, como en la
  /// app, para que salir de ella tenga a dónde volver.
  Future<void> openPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, __) => const Scaffold(body: Text('inicio')),
        ),
        GoRoute(
          path: OrderRoutes.cardPaymentPath,
          name: OrderRoutes.cardPaymentName,
          builder: (_, state) => CardPaymentPage(order: state.extra as Order),
        ),
        GoRoute(
          path: OrderRoutes.orderSuccessfulPath,
          name: OrderRoutes.orderSuccessfulName,
          builder: (_, state) => Scaffold(
            body: Text('exito:${(state.extra as Order).id}'),
          ),
        ),
        GoRoute(
          path: OrderRoutes.paymentPendingPath,
          name: OrderRoutes.paymentPendingName,
          builder: (_, state) => Scaffold(
            body: Text('pendiente:${(state.extra as Order).id}'),
          ),
        ),
      ],
    );

    await tester.pumpWidget(
      BlocProvider<CartCubit>.value(
        value: cartCubit,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    await tester.pump();
    router.push(OrderRoutes.cardPaymentPath, extra: order);
    await settle(tester);
  }

  final nameField = find.widgetWithText(TextField, 'Nombre del titular');
  final swipeButton = find.byType(SwipeToPayButton);

  SwipeToPayButton button(WidgetTester tester) =>
      tester.widget<SwipeToPayButton>(swipeButton);

  group('al abrir', () {
    testWidgets('dibuja el titular y los tres campos de tarjeta sin errores', (
      tester,
    ) async {
      await openPage(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Pago con tarjeta'), findsOneWidget);
      expect(nameField, findsOneWidget);
      expect(find.byType(CardNumberField), findsOneWidget);
      expect(find.byType(ExpirationDateField), findsOneWidget);
      expect(find.byType(SecurityCodeField), findsOneWidget);
    });

    testWidgets('avisa que los datos se envían directo a Mercado Pago', (
      tester,
    ) async {
      await openPage(tester);

      expect(
        find.text('Los datos de tu tarjeta se envían directo a Mercado Pago.'),
        findsOneWidget,
      );
    });

    testWidgets('el botón de pago empieza apagado hasta identificar la tarjeta', (
      tester,
    ) async {
      await openPage(tester);

      expect(button(tester).enabled, isFalse);
      expect(button(tester).isBusy, isFalse);
    });
  });

  group('mientras cobra', () {
    testWidgets('bloquea el titular, los campos y el botón', (tester) async {
      await openPage(tester);

      card.emit(const CardPaymentState.processing());
      await settle(tester);

      expect(tester.widget<TextField>(nameField).enabled, isFalse);
      expect(tester.widget<CardNumberField>(find.byType(CardNumberField)).enabled, isFalse);
      expect(button(tester).isBusy, isTrue);
      expect(button(tester).enabled, isFalse);
    });
  });

  group('resultado del pago', () {
    testWidgets('aprobado: vacía el carrito y abre la pantalla de éxito', (
      tester,
    ) async {
      await openPage(tester);

      card.emit(const CardPaymentState.approved('o1-000000000000'));
      await settle(tester);

      verify(() => cartCubit.clearCart()).called(1);
      expect(find.text('exito:o1-000000000000'), findsOneWidget);
    });

    testWidgets('pendiente: abre el pago pendiente y no vacía el carrito', (
      tester,
    ) async {
      await openPage(tester);

      card.emit(const CardPaymentState.pending('o1-000000000000'));
      await settle(tester);

      verifyNever(() => cartCubit.clearCart());
      expect(find.text('pendiente:o1-000000000000'), findsOneWidget);
    });

    testWidgets('rechazado: avisa el motivo y se queda en la pantalla', (
      tester,
    ) async {
      await openPage(tester);

      card.emit(const CardPaymentState.rejected('Tarjeta rechazada.'));
      await settle(tester);

      expect(find.text('Tarjeta rechazada.'), findsOneWidget);
      expect(find.text('Pago con tarjeta'), findsOneWidget);
      verifyNever(() => cartCubit.clearCart());
    });

    testWidgets('con error: avisa y se queda en la pantalla', (tester) async {
      await openPage(tester);

      card.emit(const CardPaymentState.error('No se pudo cobrar.'));
      await settle(tester);

      expect(find.text('No se pudo cobrar.'), findsOneWidget);
      expect(find.text('Pago con tarjeta'), findsOneWidget);
    });
  });

  // Se llama directamente a lo que hace el botón al terminar de deslizar:
  // estas validaciones ocurren antes de tocar el SDK de Mercado Pago.
  group('antes de cobrar', () {
    testWidgets('sin nombre del titular lo pide', (tester) async {
      await openPage(tester);

      button(tester).onSwipeCompleted();
      await settle(tester);

      expect(find.text('Escribe el nombre del titular.'), findsOneWidget);
    });

    testWidgets('con nombre pero sin tarjeta identificada lo avisa', (
      tester,
    ) async {
      await openPage(tester);
      await tester.enterText(nameField, 'APRO');

      button(tester).onSwipeCompleted();
      await settle(tester);

      expect(
        find.text('No pudimos identificar la tarjeta. Revisa el número.'),
        findsOneWidget,
      );
    });
  });

  group('salir de la pantalla', () {
    testWidgets('antes de pagar abandona el pago y vuelve al inicio', (
      tester,
    ) async {
      await openPage(tester);

      await tester.pageBack();
      await settle(tester);

      verify(() => cardCubit.abandon('o1-000000000000')).called(1);
      expect(find.text('inicio'), findsOneWidget);
    });

    testWidgets('tras un error de resultado incierto no abandona el pago', (
      tester,
    ) async {
      await openPage(tester);
      card.emit(const CardPaymentState.error('Sin conexión.'));
      await settle(tester);

      await tester.pageBack();
      await settle(tester);

      verifyNever(() => cardCubit.abandon(any()));
      expect(find.text('inicio'), findsOneWidget);
    });

    testWidgets('mientras cobra no se puede salir', (tester) async {
      await openPage(tester);
      card.emit(const CardPaymentState.processing());
      await settle(tester);

      await tester.pageBack();
      await settle(tester);

      verifyNever(() => cardCubit.abandon(any()));
      expect(find.text('Pago con tarjeta'), findsOneWidget);
    });
  });

  group('privacidad', () {
    testWidgets('protege la pantalla al abrir y la libera al salir', (
      tester,
    ) async {
      await openPage(tester);
      expect(secureCalls.map((c) => c.method), ['setSecure']);
      expect(secureCalls.map((c) => c.arguments), [true]);

      await tester.pageBack();
      await settle(tester);

      expect(secureCalls.map((c) => c.arguments), [true, false]);
    });

    testWidgets('al perder el foco tapa los datos y al volver los muestra', (
      tester,
    ) async {
      await openPage(tester);
      expect(find.byIcon(Icons.lock_outline), findsNothing);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.byIcon(Icons.lock_outline), findsOneWidget);

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.byIcon(Icons.lock_outline), findsNothing);
    });
  });
}



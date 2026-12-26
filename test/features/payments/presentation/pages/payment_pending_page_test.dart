import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/router/order_routes.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/cubits/payment_verification_cubit.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/cubits/payment_verification_state.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/pages/payment_pending_page.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockPaymentVerificationCubit cubit;
  late MockCartCubit cart;
  late MockOrder order;
  late StreamController<PaymentVerificationState> states;

  setUp(() {
    cubit = MockPaymentVerificationCubit();
    cart = MockCartCubit();
    order = MockOrder();
    states = StreamController<PaymentVerificationState>.broadcast();

    when(() => order.id).thenReturn('order-1');
    when(
      () => cubit.state,
    ).thenReturn(const PaymentVerificationState.initial());
    when(() => cubit.stream).thenAnswer((_) => states.stream);
    when(() => cubit.verify(any())).thenAnswer((_) async {});
    when(() => cubit.close()).thenAnswer((_) async {});
    when(() => cart.clearCart()).thenAnswer((_) async {});
    when(() => cart.stream).thenAnswer((_) => const Stream.empty());

    sl.registerFactory<PaymentVerificationCubit>(() => cubit);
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
    final router = GoRouter(
      initialLocation: '/previa',
      routes: [
        GoRoute(path: '/', builder: (_, _) => const Text('INICIO')),
        GoRoute(path: '/previa', builder: (_, _) => const Text('PREVIA')),
        GoRoute(
          path: '/pendiente',
          builder: (_, _) => PaymentPendingPage(order: order),
        ),
        GoRoute(
          path: '/exito',
          name: OrderRoutes.orderSuccessfulName,
          builder: (_, _) => const Text('EXITO'),
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      BlocProvider<CartCubit>.value(
        value: cart,
        child: MaterialApp.router(routerConfig: router),
      ),
    );
    unawaited(router.push('/pendiente'));
    await settle(tester);
  }

  Future<void> emit(WidgetTester tester, String status) async {
    states.add(PaymentVerificationState.status(status));
    await settle(tester);
  }

  Future<void> waitForTimeout(WidgetTester tester) async {
    for (var i = 0; i < 31; i++) {
      await tester.pump(const Duration(seconds: 4));
    }
  }

  testWidgets('muestra la espera y verifica al entrar', (tester) async {
    await pumpPage(tester);

    expect(find.text('Confirmando tu pago…'), findsOneWidget);
    verify(() => cubit.verify('order-1')).called(1);
  });

  testWidgets('vuelve a verificar cada 4 segundos', (tester) async {
    await pumpPage(tester);
    clearInteractions(cubit);

    await tester.pump(const Duration(seconds: 4));

    verify(() => cubit.verify('order-1')).called(1);
  });

  testWidgets('verifica al regresar a la app', (tester) async {
    await pumpPage(tester);
    clearInteractions(cubit);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);

    verify(() => cubit.verify('order-1')).called(1);
  });

  testWidgets('no deja salir mientras confirma', (tester) async {
    await pumpPage(tester);

    await tester.binding.handlePopRoute();
    await settle(tester);

    expect(
      find.text('Estamos confirmando tu pago. Espera un momento, por favor.'),
      findsOneWidget,
    );
    expect(find.text('Confirmando tu pago…'), findsOneWidget);
  });

  testWidgets('sigue esperando con pendingPayment o error', (tester) async {
    await pumpPage(tester);

    await emit(tester, 'pendingPayment');
    states.add(const PaymentVerificationState.error('falló'));
    await settle(tester);

    expect(find.text('Confirmando tu pago…'), findsOneWidget);
    verifyNever(() => cart.clearCart());
  });

  testWidgets('pago confirmado vacía el carrito y va a éxito', (tester) async {
    await pumpPage(tester);

    await emit(tester, 'confirmed');

    expect(find.text('EXITO'), findsOneWidget);
    verify(() => cart.clearCart()).called(1);
  });

  testWidgets('cancelado conserva el carrito y regresa', (tester) async {
    await pumpPage(tester);

    await emit(tester, 'cancelled');
    expect(
      find.text('El pago no se completó y el pedido fue cancelado.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Volver'));
    await settle(tester);

    expect(find.text('PREVIA'), findsOneWidget);
    verifyNever(() => cart.clearCart());
  });

  testWidgets('tras 2 minutos permite verificar de nuevo', (tester) async {
    await pumpPage(tester);
    await waitForTimeout(tester);
    expect(find.text('Verificar de nuevo'), findsOneWidget);
    clearInteractions(cubit);

    await tester.tap(find.text('Verificar de nuevo'));
    await tester.pump();

    expect(find.text('Confirmando tu pago…'), findsOneWidget);
    verify(() => cubit.verify('order-1')).called(1);
  });

  testWidgets('Salir vacía el carrito y va al inicio', (tester) async {
    await pumpPage(tester);
    await waitForTimeout(tester);

    await tester.tap(find.text('Salir'));
    await settle(tester);

    expect(find.text('INICIO'), findsOneWidget);
    verify(() => cart.clearCart()).called(1);
  });
}

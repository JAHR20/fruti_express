import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/enums/delivery_method.dart';
import 'package:fruti_express_jahr_admin/core/enums/payment_method_type.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_state.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_state.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/entities/cart_item.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order_preview.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/order_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/order_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/pages/checkout_page.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/router/order_routes.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/widgets/order_summary_card.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/cubit_driver.dart';
import '../../../../helpers/fakes.dart';

class _MockAuthCubit extends Mock implements AuthCubit {}

class _MockCartCubit extends Mock implements CartCubit {}

class _MockOrderCubit extends Mock implements OrderCubit {}

class _MockBranchCubit extends Mock implements BranchCubit {}

// Montos que "devolvió el servidor": distintos a los de los productos.
const _preview = OrderPreview(
  subtotal: 7000,
  shippingCost: 2000,
  discount: 500,
  total: 8500,
);

// Manzana: 2 piezas a $25.00 (con imagen, para no depender del caso sin foto).
final _apple = buildCartItem(
  productId: 'p1',
  name: 'Manzana',
  unitPrice: 2500,
  quantity: 2,
).copyWith(imageUrl: 'https://example.com/manzana.png');

Finder _inSummary(Finder what) =>
    find.descendant(of: find.byType(OrderSummaryCard), matching: what);

void main() {
  late _MockAuthCubit authCubit;
  late _MockCartCubit cartCubit;
  late _MockOrderCubit orderCubit;
  late _MockBranchCubit branchCubit;
  late CubitDriver<AuthState> auth;
  late CubitDriver<CartState> cart;
  late CubitDriver<OrderState> order;
  late CubitDriver<BranchState> branches;

  final user = buildAppUser(id: 'u1');

  setUpAll(() {
    registerFallbackValue(<CartItem>[]);
    registerFallbackValue(buildBranch());
    registerFallbackValue(buildUserProfile());
    registerFallbackValue(DeliveryMethod.pickUp);
    registerFallbackValue(PaymentMethodType.cashOnDelivery);
  });

  Future<void> anyCreate() => orderCubit.createFromCart(
    items: any(named: 'items'),
    address: any(named: 'address'),
    branch: any(named: 'branch'),
    profile: any(named: 'profile'),
    subtotal: any(named: 'subtotal'),
    calculatedShippingCost: any(named: 'calculatedShippingCost'),
    deliveryMethod: any(named: 'deliveryMethod'),
    paymentMethod: any(named: 'paymentMethod'),
    appliedDiscount: any(named: 'appliedDiscount'),
    total: any(named: 'total'),
    couponId: any(named: 'couponId'),
  );

  setUp(() {
    authCubit = _MockAuthCubit();
    cartCubit = _MockCartCubit();
    orderCubit = _MockOrderCubit();
    branchCubit = _MockBranchCubit();
    auth = CubitDriver(authCubit, const AuthState.initial());
    cart = CubitDriver(cartCubit, const CartState());
    order = CubitDriver(orderCubit, const OrderState.initial());
    branches = CubitDriver(
      branchCubit,
      BranchState(branches: [buildBranch()]),
    );

    when(anyCreate).thenAnswer((_) async {});
    when(() => cartCubit.clearCart()).thenAnswer((_) async {});
    when(() => cartCubit.validateAndApplyCoupon(any())).thenAnswer((_) async {});
    // Si setPaymentMethod devuelve Future, cambia (_) {} por (_) async {}.
    when(() => cartCubit.setPaymentMethod(any())).thenAnswer((_) {});
  });

  tearDown(() async {
    await auth.dispose();
    await cart.dispose();
    await order.dispose();
    await branches.dispose();
  });

  /// Deja el carrito listo antes de dibujar la pantalla.
  void load({
    List<CartItem>? items,
    DeliveryMethod? delivery = DeliveryMethod.homeDelivery,
    PaymentMethodType payment = PaymentMethodType.cashOnDelivery,
    bool withAddress = true,
    String? branchId = 'b1',
    OrderPreview? preview = _preview,
    bool isCalculating = false,
    bool withCoupon = false,
    String? operationError,
  }) {
    cart.emit(
      CartState(
        items: items ?? [_apple],
        deliveryMethod: delivery,
        paymentMethod: payment,
        selectedAddress: withAddress ? buildAddress() : null,
        branchId: branchId,
        orderPreview: preview,
        isCalculating: isCalculating,
        appliedCoupon: withCoupon ? buildCoupon() : null,
        operationError: operationError,
      ),
    );
  }

  void loadPickup({PaymentMethodType payment = PaymentMethodType.cashOnDelivery}) {
    load(delivery: DeliveryMethod.pickUp, withAddress: false, payment: payment);
  }

  Future<void> pumpPage(WidgetTester tester, {bool signedIn = true}) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
    auth.emit(
      signedIn
          ? AuthState.authenticated(user)
          : const AuthState.unauthenticated(),
    );

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const CheckoutPage()),
        GoRoute(
          path: OrderRoutes.orderSuccessfulPath,
          name: OrderRoutes.orderSuccessfulName,
          builder: (_, state) => Text('exito:${(state.extra as Order).id}'),
        ),
        GoRoute(
          path: OrderRoutes.cardPaymentPath,
          name: OrderRoutes.cardPaymentName,
          builder: (_, state) => Text('pago:${(state.extra as Order).id}'),
        ),
      ],
    );

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<CartCubit>.value(value: cartCubit),
          BlocProvider<OrderCubit>.value(value: orderCubit),
          BlocProvider<BranchCubit>.value(value: branchCubit),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
  }

  // Hay indicadores que no terminan de animarse: se avanza un tiempo fijo.
  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  final confirmButton = find.widgetWithText(FilledButton, 'Confirmar Pedido');
  bool isEnabled(WidgetTester tester) =>
      tester.widget<FilledButton>(confirmButton).onPressed != null;

  Future<void> confirm(WidgetTester tester) async {
    await tester.tap(confirmButton);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  group('contenido', () {
    testWidgets('muestra el título y las secciones', (tester) async {
      load();
      await pumpPage(tester);

      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text('Confirmar Pedido'),
        ),
        findsOneWidget,
      );
      expect(find.text('Detalles de entrega'), findsOneWidget);
      expect(find.text('Método de pago'), findsOneWidget);
      expect(find.text('Resumen del pedido'), findsOneWidget);
    });

    testWidgets('envío a domicilio con dirección la muestra completa', (
      tester,
    ) async {
      load();
      await pumpPage(tester);

      expect(find.text('Envío a Domicilio'), findsOneWidget);
      expect(find.text('Cambiar'), findsOneWidget);
      expect(
        find.text('Juárez #10\nCol. Centro, C.P. 64000'),
        findsOneWidget,
      );
    });

    testWidgets('envío a domicilio sin dirección pide elegir una', (
      tester,
    ) async {
      load(withAddress: false);
      await pumpPage(tester);

      expect(find.text('Por favor, selecciona una dirección.'), findsOneWidget);
    });

    testWidgets('pasar a recoger muestra la sucursal', (tester) async {
      loadPickup();
      await pumpPage(tester);

      expect(find.text('Pasar a recoger (Pick Up)'), findsOneWidget);
      expect(find.text('Centro'), findsOneWidget);
      expect(find.text('Juárez #10'), findsOneWidget);
    });

    testWidgets('mientras cargan las sucursales lo avisa', (tester) async {
      branches.emit(const BranchState());
      loadPickup();
      await pumpPage(tester);

      expect(find.text('Cargando sucursal…'), findsOneWidget);
    });

    testWidgets('si la sucursal del carrito no está en la lista, lo avisa', (
      tester,
    ) async {
      branches.emit(
        BranchState(branches: [buildBranch().copyWith(id: 'otra')]),
      );
      loadPickup();
      await pumpPage(tester);

      expect(find.text('Sucursal no disponible.'), findsOneWidget);
    });
  });

  group('productos', () {
    testWidgets('lista los productos con su cantidad', (tester) async {
      load();
      await pumpPage(tester);

      expect(find.text('Tus productos'), findsOneWidget);
      expect(find.text('Manzana'), findsOneWidget);
      expect(find.textContaining('Cantidad:'), findsOneWidget);
    });

    testWidgets('sin productos no muestra la lista', (tester) async {
      load(items: const []);
      await pumpPage(tester);

      expect(find.text('Tus productos'), findsNothing);
    });

    testWidgets('un producto sin imagen no rompe la pantalla', (tester) async {
      load(items: [buildCartItem(name: 'Pera')]);
      await pumpPage(tester);

      expect(tester.takeException(), isNull);
      expect(find.text('Pera'), findsOneWidget);
    });
  });

  group('resumen del pedido', () {
    testWidgets('muestra los montos calculados por el servidor', (
      tester,
    ) async {
      load(withCoupon: true);
      await pumpPage(tester);

      expect(_inSummary(find.text('Subtotal:')), findsOneWidget);
      expect(
        _inSummary(find.text(CurrencyFormatter.format(7000))),
        findsOneWidget,
      );
      expect(
        _inSummary(find.text(CurrencyFormatter.format(2000))),
        findsOneWidget,
      );
      expect(
        _inSummary(find.text('- ${CurrencyFormatter.format(500)}')),
        findsOneWidget,
      );
      expect(
        _inSummary(find.text(CurrencyFormatter.format(8500))),
        findsOneWidget,
      );
    });

    testWidgets('un envío de \$0 se muestra como Gratis', (tester) async {
      load(
        preview: const OrderPreview(
          subtotal: 7000,
          shippingCost: 0,
          discount: 0,
          total: 7000,
        ),
      );
      await pumpPage(tester);

      expect(_inSummary(find.text('Gratis')), findsOneWidget);
    });

    testWidgets('sin vista previa muestra montos en cero', (tester) async {
      load(preview: null);
      await pumpPage(tester);

      expect(
        _inSummary(find.text(CurrencyFormatter.format(0))),
        findsNWidgets(2),
      );
      expect(_inSummary(find.text('Gratis')), findsOneWidget);
    });

    testWidgets('el descuento aparece solo con cupón aplicado', (tester) async {
      load(withCoupon: true);
      await pumpPage(tester);
      expect(_inSummary(find.text('Descuento (PROMO10):')), findsOneWidget);
    });

    testWidgets('sin cupón no muestra la línea de descuento', (tester) async {
      load();
      await pumpPage(tester);
      expect(_inSummary(find.textContaining('Descuento')), findsNothing);
    });

    testWidgets('con cupón pero descuento en cero no muestra la línea', (
      tester,
    ) async {
      load(
        withCoupon: true,
        preview: const OrderPreview(
          subtotal: 7000,
          shippingCost: 2000,
          discount: 0,
          total: 9000,
        ),
      );
      await pumpPage(tester);
      expect(_inSummary(find.textContaining('Descuento')), findsNothing);
    });
  });

  group('método de pago', () {
    testWidgets('ofrece todos los métodos y marca el elegido', (tester) async {
      load();
      await pumpPage(tester);

      for (final method in PaymentMethodType.values) {
        expect(find.text(method.displayName), findsOneWidget);
      }
      expect(find.byIcon(Icons.radio_button_checked), findsOneWidget);
      expect(
        find.byIcon(Icons.radio_button_unchecked),
        findsNWidgets(PaymentMethodType.values.length - 1),
      );
    });

    for (final method in PaymentMethodType.values) {
      testWidgets('tocar ${method.name} lo elige', (tester) async {
        load();
        await pumpPage(tester);

        await tester.tap(find.text(method.displayName));
        await tester.pump();

        verify(() => cartCubit.setPaymentMethod(method)).called(1);
      });
    }
  });

  group('cupón', () {
    testWidgets('sin cupón invita a escribir un código', (tester) async {
      load();
      await pumpPage(tester);

      expect(find.text('¿Tienes un código de descuento?'), findsOneWidget);
      expect(
        tester
            .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Aplicar'))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('aplicar envía el código sin espacios', (tester) async {
      load();
      await pumpPage(tester);

      await tester.enterText(find.byType(TextField), '  FRUTI20  ');
      await tester.tap(find.text('Aplicar'));
      await tester.pump();

      verify(() => cartCubit.validateAndApplyCoupon('FRUTI20')).called(1);
    });

    testWidgets('un código vacío no consulta nada', (tester) async {
      load();
      await pumpPage(tester);

      await tester.enterText(find.byType(TextField), '   ');
      await tester.tap(find.text('Aplicar'));
      await tester.pump();

      verifyNever(() => cartCubit.validateAndApplyCoupon(any()));
    });

    testWidgets('con cupón aplicado el campo y el botón se apagan', (
      tester,
    ) async {
      load(withCoupon: true);
      await pumpPage(tester);

      expect(find.text('Cupón aplicado'), findsOneWidget);
      expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
      expect(
        tester
            .widget<ElevatedButton>(find.widgetWithText(ElevatedButton, 'Aplicar'))
            .onPressed,
        isNull,
      );
    });

    testWidgets('un error del cupón se avisa en un SnackBar', (tester) async {
      load();
      await pumpPage(tester);

      load(operationError: 'Cupón no válido.');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('Cupón no válido.'), findsOneWidget);
    });

    testWidgets('un cupón aplicado se celebra en un SnackBar', (tester) async {
      load();
      await pumpPage(tester);

      load(withCoupon: true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.text('¡Cupón PROMO10 aplicado con éxito!'), findsOneWidget);
    });
  });

  group('botón Confirmar Pedido', () {
    testWidgets('apagado si no se ha elegido el modo de entrega', (
      tester,
    ) async {
      load(delivery: null, withAddress: false);
      await pumpPage(tester);

      expect(isEnabled(tester), isFalse);
    });

    testWidgets('apagado con envío a domicilio y sin dirección', (
      tester,
    ) async {
      load(withAddress: false);
      await pumpPage(tester);

      expect(isEnabled(tester), isFalse);
    });

    testWidgets('encendido con envío a domicilio y dirección', (tester) async {
      load();
      await pumpPage(tester);

      expect(isEnabled(tester), isTrue);
    });

    testWidgets('encendido al pasar a recoger, sin dirección', (tester) async {
      loadPickup();
      await pumpPage(tester);

      expect(isEnabled(tester), isTrue);
    });
  });

  group('validaciones al confirmar', () {
    testWidgets('sin sesión avisa y no crea el pedido', (tester) async {
      load();
      await pumpPage(tester, signedIn: false);

      await confirm(tester);

      expect(
        find.text('Sesión expirada. Vuelve a iniciar sesión.'),
        findsOneWidget,
      );
      verifyNever(anyCreate);
    });

    testWidgets('sin sucursal activa avisa y no crea el pedido', (
      tester,
    ) async {
      load(delivery: DeliveryMethod.pickUp, withAddress: false, branchId: null);
      await pumpPage(tester);

      await confirm(tester);

      expect(find.text('Error: No hay sucursal activa'), findsOneWidget);
      verifyNever(anyCreate);
    });

    testWidgets('sin vista previa pide esperar y no crea el pedido', (
      tester,
    ) async {
      load(preview: null);
      await pumpPage(tester);

      await confirm(tester);

      expect(
        find.text('Calculando el total del pedido, por favor espera...'),
        findsOneWidget,
      );
      verifyNever(anyCreate);
    });

    testWidgets('mientras se recalcula pide esperar y no crea el pedido', (
      tester,
    ) async {
      load(isCalculating: true);
      await pumpPage(tester);

      await confirm(tester);

      expect(
        find.text('Calculando el total del pedido, por favor espera...'),
        findsOneWidget,
      );
      verifyNever(anyCreate);
    });

    testWidgets('si la sucursal no está cargada avisa y no crea el pedido', (
      tester,
    ) async {
      branches.emit(const BranchState());
      load();
      await pumpPage(tester);

      await confirm(tester);

      expect(
        find.text('No se pudo cargar la sucursal. Inténtalo de nuevo.'),
        findsOneWidget,
      );
      verifyNever(anyCreate);
    });
  });

  group('crear el pedido', () {
    testWidgets('envía los montos del servidor, no los de los productos', (
      tester,
    ) async {
      load(withCoupon: true);
      await pumpPage(tester);

      await confirm(tester);

      verify(
        () => orderCubit.createFromCart(
          items: [_apple],
          address: buildAddress(),
          branch: buildBranch(),
          profile: user.profile,
          subtotal: 7000,
          calculatedShippingCost: 2000,
          deliveryMethod: DeliveryMethod.homeDelivery,
          paymentMethod: PaymentMethodType.cashOnDelivery,
          appliedDiscount: 500,
          total: 8500,
          couponId: 'c1',
        ),
      ).called(1);
    });

    testWidgets('pasar a recoger se envía sin dirección y sin cupón', (
      tester,
    ) async {
      loadPickup();
      await pumpPage(tester);

      await confirm(tester);

      verify(
        () => orderCubit.createFromCart(
          items: [_apple],
          address: null,
          branch: buildBranch(),
          profile: user.profile,
          subtotal: 7000,
          calculatedShippingCost: 2000,
          deliveryMethod: DeliveryMethod.pickUp,
          paymentMethod: PaymentMethodType.cashOnDelivery,
          appliedDiscount: 500,
          total: 8500,
          couponId: null,
        ),
      ).called(1);
    });

    testWidgets('con tarjeta se envía el método de pago elegido', (
      tester,
    ) async {
      load(payment: PaymentMethodType.mercadoPago);
      await pumpPage(tester);

      await confirm(tester);

      verify(
        () => orderCubit.createFromCart(
          items: any(named: 'items'),
          address: any(named: 'address'),
          branch: any(named: 'branch'),
          profile: any(named: 'profile'),
          subtotal: any(named: 'subtotal'),
          calculatedShippingCost: any(named: 'calculatedShippingCost'),
          deliveryMethod: any(named: 'deliveryMethod'),
          paymentMethod: PaymentMethodType.mercadoPago,
          appliedDiscount: any(named: 'appliedDiscount'),
          total: any(named: 'total'),
          couponId: any(named: 'couponId'),
        ),
      ).called(1);
    });
  });

  // Siempre se emite "procesando" antes del resultado, como hace el cubit real:
  // la pantalla cierra el indicador de carga con un pop().
  group('después de crear el pedido', () {
    testWidgets('mientras procesa muestra el indicador de carga', (
      tester,
    ) async {
      load();
      await pumpPage(tester);

      order.emit(const OrderState.processing());
      await settle(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('pedido en efectivo: vacía el carrito y abre la pantalla de éxito', (
      tester,
    ) async {
      load();
      await pumpPage(tester);

      order.emit(const OrderState.processing());
      await settle(tester);
      order.emit(OrderState.awaitingPayment(buildOrder()));
      await settle(tester);

      expect(find.byType(CircularProgressIndicator), findsNothing);
      verify(() => cartCubit.clearCart()).called(1);
      expect(find.text('exito:o1'), findsOneWidget);
    });

    testWidgets('pedido con tarjeta: abre el pago y no vacía el carrito', (
      tester,
    ) async {
      load(payment: PaymentMethodType.mercadoPago);
      await pumpPage(tester);

      order.emit(const OrderState.processing());
      await settle(tester);
      order.emit(OrderState.awaitingPayment(buildOrder()));
      await settle(tester);

      expect(find.byType(CircularProgressIndicator), findsNothing);
      verifyNever(() => cartCubit.clearCart());
      expect(find.text('pago:o1'), findsOneWidget);
    });

    testWidgets('si falla, cierra el indicador, avisa y se queda en el checkout', (
      tester,
    ) async {
      load();
      await pumpPage(tester);

      order.emit(const OrderState.processing());
      await settle(tester);
      order.emit(const OrderState.error('No se pudo crear el pedido.'));
      await settle(tester);

      expect(find.byType(CircularProgressIndicator), findsNothing);
      expect(find.text('No se pudo crear el pedido.'), findsOneWidget);
      expect(find.text('Detalles de entrega'), findsOneWidget);
    });
  });
}
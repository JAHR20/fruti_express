import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/enums/delivery_method.dart';
import 'package:fruti_express_jahr_admin/core/enums/payment_method_type.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order_item.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/delivery_failure_reason.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/driver_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/driver_orders_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/pages/driver_orders_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockDriverOrdersCubit cubit;
  late MockContactService contact;

  final paid = PaymentMethodType.values.firstWhere(
    (m) => m != PaymentMethodType.cashOnDelivery,
  );

  setUpAll(() => registerFallbackValue(DeliveryFailureReason.values.first));

  setUp(() {
    cubit = MockDriverOrdersCubit();
    contact = MockContactService();

    when(() => cubit.state).thenReturn(const DriverOrdersState());
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(
      () => cubit.confirmDelivery(
        orderId: any(named: 'orderId'),
        confirmationCode: any(named: 'confirmationCode'),
        photoPath: any(named: 'photoPath'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => cubit.failDelivery(
        orderId: any(named: 'orderId'),
        reason: any(named: 'reason'),
        note: any(named: 'note'),
      ),
    ).thenAnswer((_) async {});
  });

  Order buildOrder(OrderStatus status, {PaymentMethodType? payment}) => Order(
    id: 'abcdef12-1',
    branchId: 'b-1',
    customerNameSnapshot: 'Ana',
    customerPhoneSnapshot: '9210000000',
    addressSnapshot: 'Calle 1',
    subtotal: 5000,
    shippingCost: 0,
    appliedDiscounts: 0,
    total: 5000,
    status: status,
    createdAt: DateTime(2026),
    deliveryMethod: DeliveryMethod.values.first,
    paymentMethod: payment ?? PaymentMethodType.cashOnDelivery,
    items: const [
      OrderItem(
        id: 'i-1',
        orderId: 'abcdef12-1',
        productId: 'p-1',
        productNameSnapshot: 'Mango',
        quantity: 2,
        unitPriceSnapshot: 2500,
      ),
    ],
  );

  Future<void> settle(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pumpPage(
    WidgetTester tester,
    List<Order> orders, {
    String? activeOrderId,
    ValueChanged<String>? onDepart,
  }) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      BlocProvider<DriverOrdersCubit>.value(
        value: cubit,
        child: MaterialApp(
          home: Scaffold(
            body: DriverOrdersPage(
              orders: orders,
              contactService: contact,
              activeOrderId: activeOrderId,
              onDepartForDelivery: onDepart,
            ),
          ),
        ),
      ),
    );
    await settle(tester);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await settle(tester);
  }

  Future<void> openConfirmSheet(WidgetTester tester, Order order) async {
    await pumpPage(tester, [order]);
    await tap(tester, find.widgetWithText(Tab, 'En Camino'));
    await tap(tester, find.text('Confirmar Entrega'));
  }

  Finder sheetButton(String text) =>
      find.widgetWithText(FilledButton, text).last;

  testWidgets('salir a entregar envía el id del pedido', (tester) async {
    String? departed;
    await pumpPage(tester, [
      buildOrder(OrderStatus.preparing),
    ], onDepart: (id) => departed = id);

    await tap(tester, find.text('Salir a Entregar'));

    expect(departed, 'abcdef12-1');
  });

  testWidgets('el pedido en proceso no muestra botón', (tester) async {
    await pumpPage(tester, [
      buildOrder(OrderStatus.preparing),
    ], activeOrderId: 'abcdef12-1');

    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Salir a Entregar'), findsNothing);
  });

  testWidgets('cada pestaña filtra por estado', (tester) async {
    await pumpPage(tester, [buildOrder(OrderStatus.onTheWay)]);
    expect(find.text('Sin pedidos por recoger'), findsOneWidget);

    await tap(tester, find.widgetWithText(Tab, 'En Camino'));

    expect(find.text('Ana'), findsOneWidget);
  });

  testWidgets('detalle en efectivo muestra el cobro', (tester) async {
    await pumpPage(tester, [buildOrder(OrderStatus.preparing)]);
    await tap(tester, find.text('Ana'));

    expect(find.text('Monto a cobrar en efectivo:'), findsOneWidget);
    expect(find.text('2  •  Mango'), findsOneWidget);
  });

  testWidgets('detalle pagado indica no cobrar', (tester) async {
    await pumpPage(tester, [
      buildOrder(OrderStatus.preparing, payment: paid),
    ]);
    await tap(tester, find.text('Ana'));

    expect(
      find.textContaining('No debes cobrar nada al cliente'),
      findsOneWidget,
    );
  });

  testWidgets('efectivo exige el código de 4 dígitos', (tester) async {
    await openConfirmSheet(tester, buildOrder(OrderStatus.onTheWay));

    await tap(tester, sheetButton('Confirmar Entrega'));
    expect(find.text('Ingresa el código de 4 dígitos'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), '1234');
    await tap(tester, sheetButton('Confirmar Entrega'));

    verify(
      () => cubit.confirmDelivery(
        orderId: 'abcdef12-1',
        confirmationCode: '1234',
        photoPath: null,
      ),
    ).called(1);
  });

  testWidgets('entrega fallida exige motivo y confirmación', (tester) async {
    await openConfirmSheet(tester, buildOrder(OrderStatus.onTheWay));
    await tap(tester, find.text('No se pudo\nentregar'));

    await tap(tester, sheetButton('Registrar entrega fallida'));
    expect(
      find.text('Elige el motivo de la entrega fallida').hitTestable(),
      findsOneWidget,
    );

    await tap(tester, find.byType(ChoiceChip).first);
    await tap(tester, sheetButton('Registrar entrega fallida'));
    await tap(tester, find.text('Sí, registrar'));

    verify(
      () => cubit.failDelivery(
        orderId: 'abcdef12-1',
        reason: DeliveryFailureReason.values.first,
        note: null,
      ),
    ).called(1);
  });

  testWidgets('cliente ausente exige foto', (tester) async {
    await openConfirmSheet(
      tester,
      buildOrder(OrderStatus.onTheWay, payment: paid),
    );
    await tap(tester, find.text('Cliente\nausente'));
    await tap(tester, sheetButton('Confirmar Entrega'));

    expect(
      find.text('Debes tomar una foto de evidencia').hitTestable(),
      findsOneWidget,
    );
  });
}
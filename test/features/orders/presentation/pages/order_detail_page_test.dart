import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/enums/delivery_method.dart';
import 'package:fruti_express_jahr_admin/core/enums/payment_method_type.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order_item.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/pages/order_detail_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  Order buildOrder({
    OrderStatus status = OrderStatus.onTheWay,
    String name = 'Ana',
  }) => Order(
    id: 'abcdef12-1',
    branchId: 'b-1',
    customerNameSnapshot: name,
    customerPhoneSnapshot: '9210000000',
    addressSnapshot: 'Calle 1',
    subtotal: 5000,
    shippingCost: 0,
    appliedDiscounts: 500,
    total: 4500,
    status: status,
    createdAt: DateTime(2026, 3, 10),
    deliveryMethod: DeliveryMethod.values.first,
    paymentMethod: PaymentMethodType.cashOnDelivery,
    confirmationCode: '4821',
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

  Future<void> pumpPage(WidgetTester tester, OrderDetailPage page) async {
    tester.view.physicalSize = const Size(600, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(home: page));
    await tester.pumpAndSettle();
  }

  testWidgets('muestra productos y resumen', (tester) async {
    await pumpPage(tester, OrderDetailPage(order: buildOrder()));

    expect(find.text('#ABCDEF12'), findsOneWidget);
    expect(find.text('2 x Mango'), findsOneWidget);
    expect(find.text('Gratis'), findsOneWidget);
    expect(find.textContaining('-'), findsOneWidget);
    expect(find.text('10 de marzo de 2026'), findsOneWidget);
  });

  testWidgets('el cliente puede mostrar su código', (tester) async {
    await pumpPage(tester, OrderDetailPage(order: buildOrder()));
    expect(find.text('4821'), findsNothing);

    await tester.tap(find.text('Mostrar'));
    await tester.pump();

    expect(find.text('4821'), findsOneWidget);
  });

  testWidgets('el personal ve al cliente y no el código', (tester) async {
    await pumpPage(
      tester,
      OrderDetailPage(order: buildOrder(), isStaffView: true),
    );

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('Efectivo contra entrega'), findsOneWidget);
    expect(find.text('Mostrar'), findsNothing);
  });

  testWidgets('Llamar usa el servicio de contacto', (tester) async {
    final contact = MockContactService();
    when(() => contact.makeCall(any())).thenAnswer((_) async {});
    await pumpPage(
      tester,
      OrderDetailPage(
        order: buildOrder(),
        isStaffView: true,
        contactService: contact,
      ),
    );

    await tester.tap(find.text('Llamar'));

    verify(() => contact.makeCall('9210000000')).called(1);
  });

  testWidgets('cancelado no muestra seguimiento ni código', (tester) async {
    await pumpPage(
      tester,
      OrderDetailPage(order: buildOrder(status: OrderStatus.cancelled)),
    );

    expect(find.text('Seguimiento'), findsNothing);
    expect(find.text('Código de confirmación'), findsNothing);
  });

  testWidgets('un nombre largo no desborda', (tester) async {
    await pumpPage(
      tester,
      OrderDetailPage(
        order: buildOrder(name: 'María de los Ángeles Hernández Villanueva'),
        isStaffView: true,
      ),
    );

    expect(tester.takeException(), isNull);
  });
}
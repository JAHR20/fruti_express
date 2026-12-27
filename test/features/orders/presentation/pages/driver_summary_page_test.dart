import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/enums/delivery_method.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/pages/driver_summary_page.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Order buildOrder(
    OrderStatus status, {
    String name = 'Ana',
    DateTime? deliveredAt,
  }) => Order(
    id: 'abcdef12-1',
    branchId: 'b-1',
    customerNameSnapshot: name,
    customerPhoneSnapshot: '9210000000',
    addressSnapshot: 'Calle 1',
    subtotal: 5000,
    shippingCost: 0,
    appliedDiscounts: 0,
    total: 5000,
    status: status,
    createdAt: DateTime(2026),
    deliveryMethod: DeliveryMethod.values.first,
    deliveredAt: deliveredAt,
    items: const [],
  );

  Future<void> pumpPage(WidgetTester tester, List<Order> orders) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: DriverSummaryPage(orders: orders))),
    );
  }

  testWidgets('sin entregas muestra el aviso', (tester) async {
    await pumpPage(tester, []);

    expect(find.text('Aún no has completado entregas hoy'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3));
  });

  testWidgets('cuenta los pedidos por estado', (tester) async {
    await pumpPage(tester, [
      buildOrder(OrderStatus.delivered, deliveredAt: DateTime.now()),
      for (var i = 0; i < 2; i++) buildOrder(OrderStatus.onTheWay),
      for (var i = 0; i < 3; i++) buildOrder(OrderStatus.preparing),
    ]);

    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(find.text(CurrencyFormatter.format(5000)), findsOneWidget);
  });

  testWidgets('no cuenta las entregas de otro día', (tester) async {
    await pumpPage(tester, [
      buildOrder(
        OrderStatus.delivered,
        name: 'Luis',
        deliveredAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ]);

    expect(find.text('Luis'), findsNothing);
    expect(find.text('Aún no has completado entregas hoy'), findsOneWidget);
  });
}
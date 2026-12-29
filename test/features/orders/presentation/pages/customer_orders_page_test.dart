import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/enums/delivery_method.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order_item.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/customer_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/customer_orders_state.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/pages/customer_orders_page.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/user_profile.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAuthCubit auth;
  late MockCustomerOrdersCubit cubit;

  final user = AppUser(
    id: 'u-1',
    email: 'ana@correo.com',
    role: UserRole.values.first,
    active: true,
    creationDate: DateTime(2026),
    profile: const UserProfile(
      id: 'u-1',
      firstName: 'Ana',
      paternalLastName: 'Cruz',
    ),
  );

  Order buildOrder(OrderStatus status) => Order(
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
    createdAt: DateTime.utc(2026, 3, 10, 2),
    deliveryMethod: DeliveryMethod.values.first,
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

  setUp(() {
    auth = MockAuthCubit();
    cubit = MockCustomerOrdersCubit();

    when(() => auth.state).thenReturn(AuthState.authenticated(user));
    when(() => auth.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => cubit.load(any())).thenAnswer((_) async {});
  });

  Future<void> pumpPage(WidgetTester tester, CustomerOrdersState state) async {
    tester.view.physicalSize = const Size(800, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => cubit.state).thenReturn(state);

    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<AuthCubit>.value(value: auth),
          BlocProvider<CustomerOrdersCubit>.value(value: cubit),
        ],
        child: const MaterialApp(home: CustomerOrdersPage()),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('carga los pedidos del usuario al entrar', (tester) async {
    await pumpPage(tester, const CustomerOrdersState.initial());

    verify(() => cubit.load('u-1')).called(1);
  });

  testWidgets('muestra el indicador de carga', (tester) async {
    await pumpPage(tester, const CustomerOrdersState.loading());

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('sin pedidos muestra el aviso', (tester) async {
    await pumpPage(tester, const CustomerOrdersState.loaded([]));

    expect(find.text('Aún no tienes pedidos'), findsOneWidget);
  });

  testWidgets('con error permite reintentar', (tester) async {
    await pumpPage(tester, const CustomerOrdersState.error('Sin conexión'));
    clearInteractions(cubit);

    await tester.tap(find.text('Reintentar'));

    expect(find.text('Sin conexión'), findsOneWidget);
    verify(() => cubit.load('u-1')).called(1);
  });

  testWidgets('muestra el detalle del pedido', (tester) async {
    await pumpPage(
      tester,
      CustomerOrdersState.loaded([buildOrder(OrderStatus.onTheWay)]),
    );

    expect(find.text('#ABCDEF12'), findsOneWidget);
    expect(find.text('2 x Mango'), findsOneWidget);
    expect(find.text(CurrencyFormatter.format(5000)), findsNWidgets(2));
  });

  testWidgets('el código está oculto hasta pulsar Mostrar', (tester) async {
    await pumpPage(
      tester,
      CustomerOrdersState.loaded([buildOrder(OrderStatus.onTheWay)]),
    );
    expect(find.text('4821'), findsNothing);

    await tester.tap(find.text('Mostrar'));
    await tester.pump();

    expect(find.text('4821'), findsOneWidget);
  });

  testWidgets('un pedido entregado no muestra código', (tester) async {
    await pumpPage(
      tester,
      CustomerOrdersState.loaded([buildOrder(OrderStatus.delivered)]),
    );

    expect(find.text('Código de confirmación'), findsNothing);
  });

  testWidgets('muestra la fecha local', (tester) async {
    await pumpPage(
      tester,
      CustomerOrdersState.loaded([buildOrder(OrderStatus.onTheWay)]),
    );
    final day = DateTime.utc(2026, 3, 10, 2).toLocal().day;

    expect(find.text('$day mar 2026'), findsOneWidget);
  });
}

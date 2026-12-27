import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/core/utils/unit_formatter.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/entities/cart_item.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/pages/product_details_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/mocks.dart';

void main() {
  late MockCartCubit cart;
  late MockProduct product;

  final unit = MeasurementUnit.values.firstWhere(
    (u) => u != MeasurementUnit.gram,
  );

  setUpAll(() => registerFallbackValue(FakeCartItem()));

  setUp(() {
    cart = MockCartCubit();
    product = MockProduct();

    when(() => cart.stream).thenAnswer((_) => const Stream.empty());
    when(() => cart.setActiveBranch(any())).thenAnswer((_) async {});
    when(() => cart.addItem(any())).thenAnswer((_) async => null);

    when(() => product.id).thenReturn('p-1');
    when(() => product.name).thenReturn('Mango');
    when(() => product.imageUrl).thenReturn(null);
    when(() => product.description).thenReturn(null);
    when(() => product.currentPrice).thenReturn(2500);
    when(() => product.measurementUnit).thenReturn(unit);
    when(() => product.stock).thenReturn(2);
    when(() => product.hasDiscount).thenReturn(false);
    when(() => product.comparisonPrice).thenReturn(null);
    when(() => product.discountPercentage).thenReturn(0);
  });

  Future<void> pumpPage(WidgetTester tester) async {
    final navigator = GlobalKey<NavigatorState>();

    await tester.pumpWidget(
      BlocProvider<CartCubit>.value(
        value: cart,
        child: MaterialApp(
          navigatorKey: navigator,
          home: const Scaffold(body: Text('PREVIA')),
        ),
      ),
    );
    navigator.currentState!.push(
      MaterialPageRoute<void>(
        builder: (_) => ProductDetailsPage(product: product, branchId: 'b-1'),
      ),
    );
    await tester.pumpAndSettle();
  }

  Finder button(IconData icon) => find.widgetWithIcon(CircleAvatar, icon);

  testWidgets('muestra los datos del producto', (tester) async {
    await pumpPage(tester);

    expect(find.text('Mango'), findsOneWidget);
    expect(find.text('Categoría desconocida'), findsOneWidget);
    expect(find.text('Sin descripción disponible.'), findsOneWidget);
    expect(find.text('Agregar al carrito'), findsOneWidget);
  });

  testWidgets('sumar actualiza cantidad y total', (tester) async {
    await pumpPage(tester);

    await tester.tap(button(Icons.add));
    await tester.pump();

    expect(find.text(unit.format(2)), findsOneWidget);
    expect(find.text(CurrencyFormatter.format(5000)), findsOneWidget);
  });

  testWidgets('no deja pasar del stock', (tester) async {
    await pumpPage(tester);

    await tester.tap(button(Icons.add));
    await tester.pump();
    await tester.tap(button(Icons.add));
    await tester.pump();

    expect(
      find.text('Límite alcanzado. Solo quedan ${unit.format(2)}'),
      findsOneWidget,
    );
    expect(find.text(unit.format(2)), findsOneWidget);
  });

  testWidgets('no baja del mínimo', (tester) async {
    await pumpPage(tester);

    await tester.tap(button(Icons.remove));
    await tester.pump();

    expect(find.text(unit.format(1)), findsOneWidget);
  });

  testWidgets('agrega al carrito y regresa', (tester) async {
    await pumpPage(tester);

    await tester.tap(find.text('Agregar al carrito'));
    await tester.pumpAndSettle();

    verify(() => cart.setActiveBranch('b-1')).called(1);
    final item =
        verify(() => cart.addItem(captureAny())).captured.single as CartItem;
    expect(item.productId, 'p-1');
    expect(item.quantity, 1);
    expect(item.unitPrice, 2500);
    expect(find.text('PREVIA'), findsOneWidget);
  });

  testWidgets('sin stock muestra AGOTADO', (tester) async {
    when(() => product.stock).thenReturn(0);
    await pumpPage(tester);

    expect(find.text('AGOTADO'), findsOneWidget);
    expect(button(Icons.add), findsNothing);
  });

  testWidgets('en gramos, menos del mínimo cuenta como agotado', (
    tester,
  ) async {
    when(() => product.measurementUnit).thenReturn(MeasurementUnit.gram);
    when(() => product.stock).thenReturn(500);
    await pumpPage(tester);

    expect(find.text('AGOTADO'), findsOneWidget);
  });

  testWidgets('si falla al agregar, avisa y no se cierra', (tester) async {
    when(() => cart.addItem(any())).thenAnswer((_) async => 'Sin stock');
    await pumpPage(tester);

    await tester.tap(find.text('Agregar al carrito'));
    await tester.pumpAndSettle();

    expect(find.text('Sin stock'), findsOneWidget);
    expect(find.text('Producto agregado al carrito'), findsNothing);
    expect(find.text('Mango'), findsOneWidget);
  });
}

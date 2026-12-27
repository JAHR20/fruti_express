import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_cubit.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_state.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/pages/category_products_page.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/widgets/product_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/mocks.dart';

void main() {
  late MockCustomerProductsCubit cubit;
  late MockCategory category;

  setUp(() {
    cubit = MockCustomerProductsCubit();
    category = MockCategory();

    when(() => category.id).thenReturn('c-1');
    when(() => category.name).thenReturn('Frutas');
    when(() => cubit.state).thenReturn(const CustomerProductsState());
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(
      () => cubit.loadProductsByCategory(any(), any()),
    ).thenAnswer((_) async {});
  });

  Product buildProduct(int i) {
    final product = MockProduct();
    when(() => product.id).thenReturn('p-$i');
    when(() => product.name).thenReturn('Mango $i');
    when(() => product.imageUrl).thenReturn(null);
    when(() => product.currentPrice).thenReturn(2500);
    when(() => product.stock).thenReturn(5);
    when(() => product.hasDiscount).thenReturn(false);
    when(() => product.measurementUnit).thenReturn(
      MeasurementUnit.values.firstWhere((u) => u != MeasurementUnit.gram),
    );
    return product;
  }

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      BlocProvider<CustomerProductsCubit>.value(
        value: cubit,
        child: MaterialApp(
          home: CategoryProductsPage(category: category, branchId: 'b-1'),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> pullToRefresh(WidgetTester tester) async {
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 400),
      1000,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('muestra el nombre y la categoría vacía', (tester) async {
    await pumpPage(tester);

    expect(find.text('Frutas'), findsOneWidget);
    expect(find.text('Categoría vacía'), findsOneWidget);
  });

  testWidgets('muestra el indicador de carga', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const CustomerProductsState(isLoading: true));
    await pumpPage(tester);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('muestra el error', (tester) async {
    when(
      () => cubit.state,
    ).thenReturn(const CustomerProductsState(errorMessage: 'Sin conexión'));
    await pumpPage(tester);

    expect(find.text('Sin conexión'), findsOneWidget);
  });

  testWidgets('muestra los productos', (tester) async {
    final items = List.generate(2, buildProduct);
    when(
      () => cubit.state,
    ).thenReturn(CustomerProductsState(products: items));
    await pumpPage(tester);

    expect(find.byType(ProductCard), findsNWidgets(2));
  });

  testWidgets('al deslizar recarga la categoría', (tester) async {
    await pumpPage(tester);
    await pullToRefresh(tester);

    verify(() => cubit.loadProductsByCategory('c-1', 'b-1')).called(1);
  });
}
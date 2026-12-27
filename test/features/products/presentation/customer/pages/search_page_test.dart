import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/categories/presentation/cubits/category_cubit.dart';
import 'package:fruti_express_jahr_admin/features/categories/presentation/cubits/category_state.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_cubit.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_state.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/pages/search_page.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/widgets/product_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/mocks.dart';

void main() {
  late MockCustomerProductsCubit products;
  late MockCategoryCubit categories;

  setUp(() {
    products = MockCustomerProductsCubit();
    categories = MockCategoryCubit();

    when(() => products.state).thenReturn(const CustomerProductsState());
    when(() => products.stream).thenAnswer((_) => const Stream.empty());
    when(() => products.search(any(), any())).thenAnswer((_) async {});
    when(() => categories.state).thenReturn(const CategoryState());
    when(() => categories.stream).thenAnswer((_) => const Stream.empty());
  });

  Product buildProduct(int i) {
    final product = MockProduct();
    when(() => product.id).thenReturn('p-$i');
    when(() => product.name).thenReturn('Mango $i');
    when(() => product.imageUrl).thenReturn(null);
    when(() => product.categoryId).thenReturn('c-1');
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
      MultiBlocProvider(
        providers: [
          BlocProvider<CustomerProductsCubit>.value(value: products),
          BlocProvider<CategoryCubit>.value(value: categories),
        ],
        child: const MaterialApp(home: SearchPage(branchId: 'b-1')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  Future<void> type(WidgetTester tester, String text) async {
    await tester.enterText(find.byType(TextField), text);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('muestra el estado inicial sin buscar', (tester) async {
    await pumpPage(tester);

    expect(find.text('Busca tus favoritos'), findsOneWidget);
    verifyNever(() => products.search(any(), any()));
  });

  testWidgets('busca el texto sin espacios', (tester) async {
    await pumpPage(tester);
    await type(tester, '  mango ');

    verify(() => products.search('mango', 'b-1')).called(1);
  });

  testWidgets('solo espacios no busca', (tester) async {
    await pumpPage(tester);
    await type(tester, '   ');

    verifyNever(() => products.search(any(), any()));
  });

  testWidgets('muestra el indicador de carga', (tester) async {
    when(
      () => products.state,
    ).thenReturn(const CustomerProductsState(isLoading: true));
    await pumpPage(tester);
    await type(tester, 'mango');

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('muestra el error', (tester) async {
    when(
      () => products.state,
    ).thenReturn(const CustomerProductsState(errorMessage: 'Sin conexión'));
    await pumpPage(tester);
    await type(tester, 'mango');

    expect(find.text('Sin conexión'), findsOneWidget);
  });

  testWidgets('avisa cuando no hay resultados', (tester) async {
    await pumpPage(tester);
    await type(tester, 'xyz');

    expect(find.text('Sin resultados'), findsOneWidget);
  });

  testWidgets('borrar el texto regresa al inicio', (tester) async {
    await pumpPage(tester);
    await type(tester, 'mango');

    await tester.tap(find.byIcon(Icons.clear));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(seconds: 1));

    expect(find.text('Busca tus favoritos'), findsOneWidget);
  });

  testWidgets('muchos resultados no desbordan la pantalla', (tester) async {
    final items = List.generate(6, buildProduct);
    when(
      () => products.state,
    ).thenReturn(CustomerProductsState(branchId: 'b-1', products: items));
    await pumpPage(tester);
    await type(tester, 'mango');

    expect(find.byType(ProductCard), findsNWidgets(6));
  });
}

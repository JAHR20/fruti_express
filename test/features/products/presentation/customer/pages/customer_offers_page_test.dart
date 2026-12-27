import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_cubit.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_state.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/pages/customer_offers_page.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/widgets/product_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/mocks.dart';

void main() {
  late MockCustomerProductsCubit cubit;

  setUp(() {
    cubit = MockCustomerProductsCubit();

    when(() => cubit.state).thenReturn(const CustomerProductsState());
    when(() => cubit.stream).thenAnswer((_) => const Stream.empty());
    when(
      () => cubit.loadOffers(any(), categoryId: any(named: 'categoryId')),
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

  Future<void> pumpPage(
    WidgetTester tester, [
    CustomerProductsState state = const CustomerProductsState(),
  ]) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => cubit.state).thenReturn(state);

    await tester.pumpWidget(
      BlocProvider<CustomerProductsCubit>.value(
        value: cubit,
        child: const MaterialApp(home: CustomerOffersPage(branchId: 'b-1')),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  testWidgets('muestra el indicador de carga', (tester) async {
    await pumpPage(tester, const CustomerProductsState(isLoading: true));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('muestra el error', (tester) async {
    await pumpPage(
      tester,
      const CustomerProductsState(errorMessage: 'Sin conexión'),
    );

    expect(find.text('Sin conexión'), findsOneWidget);
  });

  testWidgets('sin ofertas no ofrece ver todas', (tester) async {
    await pumpPage(tester);

    expect(find.text('Sin ofertas por ahora'), findsOneWidget);
    expect(find.text('Ver todas las ofertas'), findsNothing);
  });

  testWidgets('categoría sin ofertas permite ver todas', (tester) async {
    await pumpPage(
      tester,
      const CustomerProductsState(offersCategoryId: 'c-1'),
    );

    await tester.tap(find.text('Ver todas las ofertas'));
    await tester.pump();

    verify(() => cubit.loadOffers('b-1')).called(1);
  });

  testWidgets('avisa si la categoría ya no existe', (tester) async {
    await pumpPage(
      tester,
      const CustomerProductsState(
        offersCategoryId: 'c-1',
        offersCategoryUnavailable: true,
      ),
    );

    expect(
      find.textContaining('Esa categoría ya no está disponible'),
      findsOneWidget,
    );
    expect(find.text('Ver todas las ofertas'), findsNothing);
  });

  testWidgets('muestra los productos en oferta', (tester) async {
    final items = List.generate(2, buildProduct);
    await pumpPage(tester, CustomerProductsState(products: items));

    expect(find.byType(ProductCard), findsNWidgets(2));
  });

  testWidgets('al deslizar recarga la misma categoría', (tester) async {
    await pumpPage(
      tester,
      const CustomerProductsState(offersCategoryId: 'c-1'),
    );

    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 400),
      1000,
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));

    verify(() => cubit.loadOffers('b-1', categoryId: 'c-1')).called(1);
  });
}
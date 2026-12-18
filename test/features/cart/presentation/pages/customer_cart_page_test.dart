import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/entities/cart_item.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_state.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/pages/customer_cart_page.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/widgets/cart_item_tile.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/router/order_routes.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_cubit.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_state.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/cubit_driver.dart';
import '../../../../helpers/fakes.dart';

class _MockCartCubit extends Mock implements CartCubit {}

class _MockProductsCubit extends Mock implements CustomerProductsCubit {}

Product _product(String id, {int stock = 10}) =>
    buildProduct().copyWith(id: id, stock: stock);

/// La fila del carrito de ese producto.
Finder _tile(String name) =>
    find.ancestor(of: find.text(name), matching: find.byType(CartItemTile));

Finder _inTile(String name, Finder what) =>
    find.descendant(of: _tile(name), matching: what);

void main() {
  late _MockCartCubit cartCubit;
  late _MockProductsCubit productsCubit;
  late CubitDriver<CartState> cart;
  late CubitDriver<CustomerProductsState> products;

  // Manzana: 2 piezas a $25.00 = $50.00. Pera: 3 piezas a $30.00 = $90.00.
  final apple = buildCartItem(
    productId: 'p1',
    name: 'Manzana',
    unitPrice: 2500,
    quantity: 2,
  );
  final pear = buildCartItem(
    productId: 'p2',
    name: 'Pera',
    unitPrice: 3000,
    quantity: 3,
  );
  // Aguacate: 1.5 kg a $60.00 el kilo.
  final avocado = buildCartItem(
    productId: 'p3',
    name: 'Aguacate',
    unitPrice: 6000,
    quantity: 1500,
    measurementUnit: MeasurementUnit.gram,
  );

  setUp(() {
    cartCubit = _MockCartCubit();
    productsCubit = _MockProductsCubit();
    cart = CubitDriver(cartCubit, const CartState());
    products = CubitDriver(productsCubit, const CustomerProductsState());

    when(() => cartCubit.clearCart()).thenAnswer((_) async {});
    when(() => cartCubit.removeItem(any())).thenAnswer((_) async {});
    when(() => cartCubit.updateQuantity(any(), any())).thenAnswer((_) async {});
    when(
      () => productsCubit.loadProductsByBranch(any()),
    ).thenAnswer((_) async {});
  });

  tearDown(() async {
    await cart.dispose();
    await products.dispose();
  });

  /// Deja el estado listo antes de dibujar la pantalla.
  void load({
    List<CartItem>? items,
    List<Product>? available,
    bool productsLoading = false,
    String? processingProductId,
    bool isLoading = false,
    String? errorMessage,
  }) {
    cart.emit(
      CartState(
        items: items ?? [apple, pear],
        processingProductId: processingProductId,
        isLoading: isLoading,
        errorMessage: errorMessage,
      ),
    );
    products.emit(
      CustomerProductsState(
        products: available ?? [_product('p1'), _product('p2')],
        isLoading: productsLoading,
      ),
    );
  }

  Future<void> pumpPage(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final router = GoRouter(
      routes: [
        GoRoute(path: '/', builder: (_, __) => const CustomerCartPage()),
        GoRoute(
          path: OrderRoutes.checkoutPath,
          name: OrderRoutes.checkoutName,
          builder: (_, __) =>
              const Scaffold(body: Text('pantalla de checkout')),
        ),
      ],
    );

    // Los cubits van fuera de MaterialApp para que los diálogos y las rutas
    // que se abren sobre el navegador también los encuentren.
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<CartCubit>.value(value: cartCubit),
          BlocProvider<CustomerProductsCubit>.value(value: productsCubit),
        ],
        child: MaterialApp.router(routerConfig: router),
      ),
    );
  }

  final checkoutButton = find.widgetWithText(ElevatedButton, 'Checkout');
  const unavailableWarning =
      'Elimina los productos no disponibles para continuar.';

  group('contenido', () {
    testWidgets(
      'muestra el título y cada producto con su cantidad y subtotal',
      (tester) async {
        load();
        await pumpPage(tester);

        expect(find.text('Mi Carrito'), findsOneWidget);
        expect(_inTile('Manzana', find.text('2 pza')), findsOneWidget);
        expect(
          _inTile('Manzana', find.text(CurrencyFormatter.format(5000))),
          findsOneWidget,
        );
        expect(_inTile('Pera', find.text('3 pza')), findsOneWidget);
        expect(
          _inTile('Pera', find.text(CurrencyFormatter.format(9000))),
          findsOneWidget,
        );
      },
    );

    testWidgets('cuenta los productos distintos del carrito', (tester) async {
      load();
      await pumpPage(tester);

      expect(find.text('2 items'), findsOneWidget);
    });

    testWidgets('la barra de cobro suma todos los productos', (tester) async {
      load();
      await pumpPage(tester);

      expect(find.text('Subtotal:'), findsOneWidget);
      expect(find.text(CurrencyFormatter.format(14000)), findsOneWidget);
    });

    testWidgets('un producto por peso muestra los kilos', (tester) async {
      load(items: [avocado], available: [_product('p3')]);
      await pumpPage(tester);

      // El peso se muestra bajo el nombre y en el contador de la cantidad.
      expect(_inTile('Aguacate', find.text('1.5 Kg')), findsNWidgets(2));
    });
  });

  group('estados de la pantalla', () {
    testWidgets('muestra el indicador mientras carga el carrito vacío', (
      tester,
    ) async {
      load(items: const [], isLoading: true);
      await pumpPage(tester);

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Carrito vacío'), findsNothing);
    });

    testWidgets('un error con el carrito vacío se muestra en pantalla', (
      tester,
    ) async {
      load(items: const [], errorMessage: 'No se pudo cargar el carrito.');
      await pumpPage(tester);

      expect(find.text('No se pudo cargar el carrito.'), findsOneWidget);
    });

    testWidgets(
      'un carrito vacío muestra el estado vacío y no la barra de cobro',
      (tester) async {
        load(items: const []);
        await pumpPage(tester);

        expect(find.text('Carrito vacío'), findsOneWidget);
        expect(find.text('Checkout'), findsNothing);
      },
    );

    testWidgets(
      'al recargar con productos conserva la lista y no muestra el indicador',
      (tester) async {
        load(isLoading: true);
        await pumpPage(tester);

        expect(find.byType(CartItemTile), findsNWidgets(2));
        expect(find.byType(CircularProgressIndicator), findsNothing);
      },
    );

    testWidgets('un error con productos en el carrito no tapa la lista', (
      tester,
    ) async {
      load(errorMessage: 'Sin conexión.');
      await pumpPage(tester);

      expect(find.text('Sin conexión.'), findsNothing);
      expect(find.byType(CartItemTile), findsNWidgets(2));
    });
  });

  group('disponibilidad de productos', () {
    testWidgets('con todos disponibles se puede continuar', (tester) async {
      load();
      await pumpPage(tester);

      expect(find.text('Agotado'), findsNothing);
      expect(find.text(unavailableWarning), findsNothing);
      expect(
        tester.widget<ElevatedButton>(checkoutButton).onPressed,
        isNotNull,
      );
    });

    testWidgets(
      'un producto que ya no está se marca Agotado y bloquea el cobro',
      (tester) async {
        load(available: [_product('p1')]);
        await pumpPage(tester);

        expect(_inTile('Pera', find.text('Agotado')), findsOneWidget);
        expect(find.text('Agotado'), findsOneWidget);
        expect(find.text(unavailableWarning), findsOneWidget);
        expect(tester.widget<ElevatedButton>(checkoutButton).onPressed, isNull);
        // Solo la fila disponible conserva sus botones de cantidad.
        expect(find.byIcon(Icons.add), findsOneWidget);
      },
    );

    testWidgets('mientras cargan los productos no se marca nada como agotado', (
      tester,
    ) async {
      load(available: const [], productsLoading: true);
      await pumpPage(tester);

      expect(find.text('Agotado'), findsNothing);
      expect(
        tester.widget<ElevatedButton>(checkoutButton).onPressed,
        isNotNull,
      );
    });
  });

  group('cantidad y eliminar', () {
    testWidgets('+ sube una pieza', (tester) async {
      load();
      await pumpPage(tester);

      await tester.tap(_inTile('Manzana', find.byIcon(Icons.add)));
      await tester.pump();

      verify(() => cartCubit.updateQuantity('p1', 3)).called(1);
    });

    testWidgets('- baja una pieza', (tester) async {
      load();
      await pumpPage(tester);

      await tester.tap(_inTile('Manzana', find.byIcon(Icons.remove)));
      await tester.pump();

      verify(() => cartCubit.updateQuantity('p1', 1)).called(1);
    });

    testWidgets('sin stock suficiente avisa y no cambia la cantidad', (
      tester,
    ) async {
      load(available: [_product('p1', stock: 2), _product('p2')]);
      await pumpPage(tester);

      await tester.tap(_inTile('Manzana', find.byIcon(Icons.add)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.textContaining('Stock insuficiente'), findsOneWidget);
      verifyNever(() => cartCubit.updateQuantity(any(), any()));
    });

    testWidgets('en un producto por peso, + y - cambian de a un kilo', (
      tester,
    ) async {
      load(items: [avocado], available: [_product('p3', stock: 10000)]);
      await pumpPage(tester);

      await tester.tap(_inTile('Aguacate', find.byIcon(Icons.add)));
      await tester.pump();
      await tester.tap(_inTile('Aguacate', find.byIcon(Icons.remove)));
      await tester.pump();

      verify(() => cartCubit.updateQuantity('p3', 2500)).called(1);
      verify(() => cartCubit.updateQuantity('p3', 500)).called(1);
    });

    testWidgets('el icono de basura quita ese producto', (tester) async {
      load();
      await pumpPage(tester);

      await tester.tap(_inTile('Pera', find.byIcon(Icons.delete_outline)));
      await tester.pump();

      verify(() => cartCubit.removeItem('p2')).called(1);
    });

    testWidgets(
      'una fila en proceso muestra progreso y no actúa, pero las demás sí',
      (tester) async {
        load(processingProductId: 'p1');
        await pumpPage(tester);

        expect(
          _inTile('Manzana', find.byType(CircularProgressIndicator)),
          findsOneWidget,
        );

        await tester.tap(_inTile('Manzana', find.byIcon(Icons.add)));
        await tester.tap(_inTile('Manzana', find.byIcon(Icons.delete_outline)));
        await tester.pump();
        verifyNever(() => cartCubit.updateQuantity('p1', any()));
        verifyNever(() => cartCubit.removeItem('p1'));

        await tester.tap(_inTile('Pera', find.byIcon(Icons.add)));
        await tester.pump();
        verify(() => cartCubit.updateQuantity('p2', 4)).called(1);
      },
    );
  });

  group('vaciar el carrito', () {
    testWidgets('el botón pide confirmación antes de vaciar', (tester) async {
      load();
      await pumpPage(tester);

      await tester.tap(find.byIcon(Icons.delete_sweep));
      await tester.pumpAndSettle();

      expect(find.text('Vaciar carrito'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
      verifyNever(() => cartCubit.clearCart());
    });

    testWidgets('confirmar vacía el carrito y cierra el diálogo', (
      tester,
    ) async {
      load();
      await pumpPage(tester);
      await tester.tap(find.byIcon(Icons.delete_sweep));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Vaciar'));
      await tester.pumpAndSettle();

      verify(() => cartCubit.clearCart()).called(1);
      expect(find.byType(AlertDialog), findsNothing);
    });

    testWidgets('cancelar cierra el diálogo y no vacía nada', (tester) async {
      load();
      await pumpPage(tester);
      await tester.tap(find.byIcon(Icons.delete_sweep));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      verifyNever(() => cartCubit.clearCart());
    });
  });

  group('checkout', () {
    testWidgets('con todo disponible, Checkout abre la pantalla de checkout', (
      tester,
    ) async {
      load();
      await pumpPage(tester);

      await tester.tap(checkoutButton);
      await tester.pumpAndSettle();

      expect(find.text('pantalla de checkout'), findsOneWidget);
    });

    testWidgets('con un producto agotado, Checkout no navega', (tester) async {
      load(available: [_product('p1')]);
      await pumpPage(tester);

      await tester.tap(checkoutButton);
      await tester.pumpAndSettle();

      expect(find.text('pantalla de checkout'), findsNothing);
      expect(find.text('Mi Carrito'), findsOneWidget);
    });
  });

  group('actualización de productos', () {
    // Anota cada llamada a loadProductsByBranch; la acción puede cambiar el
    // estado de los productos, como lo haría la recarga real.
    void onLoadProducts(Future<void> Function(int call) action) {
      var calls = 0;
      when(
        () => productsCubit.loadProductsByBranch(any()),
      ).thenAnswer((_) async => action(++calls));
    }

    testWidgets('al abrir el carrito recarga los productos de la sucursal', (
      tester,
    ) async {
      load();
      await pumpPage(tester);
      await tester.pump();

      verify(() => productsCubit.loadProductsByBranch('b1')).called(1);
    });

    testWidgets('un carrito vacío no recarga nada', (tester) async {
      load(items: const []);
      await pumpPage(tester);
      await tester.pump();

      verifyNever(() => productsCubit.loadProductsByBranch(any()));
    });

    testWidgets(
      'al pagar vuelve a cargar los productos y, si todo sigue disponible, abre el checkout',
      (tester) async {
        load();
        await pumpPage(tester);
        await tester.pump();

        await tester.tap(checkoutButton);
        await tester.pumpAndSettle();

        verify(() => productsCubit.loadProductsByBranch('b1')).called(2);
        expect(find.text('pantalla de checkout'), findsOneWidget);
      },
    );

    testWidgets(
      'si al pagar un producto ya no está, no abre el checkout y avisa',
      (tester) async {
        load();
        onLoadProducts((call) async {
          if (call == 2) {
            products.emit(CustomerProductsState(products: [_product('p1')]));
          }
        });
        await pumpPage(tester);
        await tester.pump();

        await tester.tap(checkoutButton);
        await tester.pumpAndSettle();

        expect(find.text('pantalla de checkout'), findsNothing);
        expect(find.textContaining('ya no están disponibles'), findsOneWidget);
        expect(_inTile('Pera', find.text('Agotado')), findsOneWidget);
        expect(tester.widget<ElevatedButton>(checkoutButton).onPressed, isNull);
      },
    );

    testWidgets(
      'si falla la recarga al pagar, no abre el checkout y muestra el error',
      (tester) async {
        load();
        onLoadProducts((call) async {
          if (call == 2) {
            products.emit(
              CustomerProductsState(
                products: [_product('p1'), _product('p2')],
                errorMessage: 'Sin conexión.',
              ),
            );
          }
        });
        await pumpPage(tester);
        await tester.pump();

        await tester.tap(checkoutButton);
        await tester.pumpAndSettle();

        expect(find.text('pantalla de checkout'), findsNothing);
        expect(find.text('Sin conexión.'), findsOneWidget);
      },
    );

    testWidgets(
      'mientras revisa, el botón muestra progreso y no se puede tocar otra vez',
      (tester) async {
        load();
        final reloading = Completer<void>();
        onLoadProducts(
          (call) => call == 2 ? reloading.future : Future<void>.value(),
        );
        await pumpPage(tester);
        await tester.pump();

        await tester.tap(checkoutButton);
        await tester.pump();

        final button = find.byType(ElevatedButton);
        expect(tester.widget<ElevatedButton>(button).onPressed, isNull);
        expect(
          find.descendant(
            of: button,
            matching: find.byType(CircularProgressIndicator),
          ),
          findsOneWidget,
        );

        reloading.complete();
        await tester.pumpAndSettle();

        expect(find.text('pantalla de checkout'), findsOneWidget);
        verify(() => productsCubit.loadProductsByBranch('b1')).called(2);
      },
    );
    testWidgets(
      'una cantidad mayor al stock se marca con lo que queda y bloquea el cobro',
      (tester) async {
        load(available: [_product('p1', stock: 1), _product('p2')]);
        await pumpPage(tester);
        await tester.pump();

        expect(
          _inTile('Manzana', find.textContaining('Solo quedan')),
          findsOneWidget,
        );
        expect(
          _inTile('Pera', find.textContaining('Solo quedan')),
          findsNothing,
        );
        expect(
          find.text('Ajusta las cantidades marcadas para continuar.'),
          findsOneWidget,
        );
        expect(tester.widget<ElevatedButton>(checkoutButton).onPressed, isNull);
      },
    );

    testWidgets('una cantidad igual al stock sí deja continuar', (
      tester,
    ) async {
      load(available: [_product('p1', stock: 2), _product('p2', stock: 3)]);
      await pumpPage(tester);
      await tester.pump();

      expect(find.textContaining('Solo quedan'), findsNothing);
      expect(
        tester.widget<ElevatedButton>(checkoutButton).onPressed,
        isNotNull,
      );
    });

    testWidgets('si al pagar el stock bajó, no abre el checkout y avisa', (
      tester,
    ) async {
      load();
      onLoadProducts((call) async {
        if (call == 2) {
          products.emit(
            CustomerProductsState(
              products: [_product('p1', stock: 1), _product('p2')],
            ),
          );
        }
      });
      await pumpPage(tester);
      await tester.pump();

      await tester.tap(checkoutButton);
      await tester.pumpAndSettle();

      expect(find.text('pantalla de checkout'), findsNothing);
      expect(
        find.textContaining('superan el stock disponible'),
        findsOneWidget,
      );
      expect(
        _inTile('Manzana', find.textContaining('Solo quedan')),
        findsOneWidget,
      );
    });
  });
}

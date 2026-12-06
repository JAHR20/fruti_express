import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/enums/delivery_method.dart';
import 'package:fruti_express_jahr_admin/core/enums/payment_method_type.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/services/location/location_service.dart';
import 'package:fruti_express_jahr_admin/core/utils/unit_formatter.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/entities/address.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/entities/cart_item.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/use_cases/clear_cart_use_case.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/use_cases/get_cart_use_case.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/use_cases/save_cart_use_case.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_cubit.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_state.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/entities/coupon.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/use_cases/validate_and_apply_coupon_use_case.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/use_cases/get_current_stock_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order_preview.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/get_order_preview_use_case.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/shipping_config.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

class MockGetCart extends Mock implements GetCartUseCase {}

class MockSaveCart extends Mock implements SaveCartUseCase {}

class MockClearCart extends Mock implements ClearCartUseCase {}

class MockLocationService extends Mock implements LocationService {}

class MockGetCurrentStock extends Mock implements GetCurrentStockUseCase {}

class MockValidateCoupon extends Mock
    implements ValidateAndApplyCouponUseCase {}

class MockGetOrderPreview extends Mock implements GetOrderPreviewUseCase {}

class MockCartItem extends Mock implements CartItem {}

class MockOrderPreview extends Mock implements OrderPreview {}

class MockCoupon extends Mock implements Coupon {}

class MockBranch extends Mock implements Branch {}

class MockShippingConfig extends Mock implements ShippingConfig {}

class MockAddress extends Mock implements Address {}

/// Permite dejar el estado preparado sin pasar por todos los casos de uso.
class TestCartCubit extends CartCubit {
  TestCartCubit({
    required super.getCartUseCase,
    required super.saveCartUseCase,
    required super.clearCartUseCase,
    required super.locationService,
    required super.getCurrentStockUseCase,
    required super.validateAndApplyCouponUseCase,
    required super.getOrderPreviewUseCase,
  });

  void seed(CartState state) => emit(state);
}

void main() {
  late MockGetCart getCart;
  late MockSaveCart saveCart;
  late MockClearCart clearCart;
  late MockLocationService location;
  late MockGetCurrentStock getCurrentStock;
  late MockValidateCoupon validateCoupon;
  late MockGetOrderPreview getOrderPreview;
  late MockOrderPreview preview;
  late TestCartCubit cubit;

  setUpAll(() {
    registerFallbackValue(<CartItem>[]);
    registerFallbackValue(<Map<String, dynamic>>[]);
  });

  setUp(() {
    getCart = MockGetCart();
    saveCart = MockSaveCart();
    clearCart = MockClearCart();
    location = MockLocationService();
    getCurrentStock = MockGetCurrentStock();
    validateCoupon = MockValidateCoupon();
    getOrderPreview = MockGetOrderPreview();
    preview = MockOrderPreview();

    when(() => preview.subtotal).thenReturn(5000);
    when(() => saveCart.execute(any())).thenAnswer((_) async {});
    when(() => clearCart.execute()).thenAnswer((_) async {});
    when(
      () => getOrderPreview(
        branchId: any(named: 'branchId'),
        items: any(named: 'items'),
        deliveryMethod: any(named: 'deliveryMethod'),
        couponId: any(named: 'couponId'),
        customerLatitude: any(named: 'customerLatitude'),
        customerLongitude: any(named: 'customerLongitude'),
      ),
    ).thenReturn(TaskEither.right(preview));

    cubit = TestCartCubit(
      getCartUseCase: getCart,
      saveCartUseCase: saveCart,
      clearCartUseCase: clearCart,
      locationService: location,
      getCurrentStockUseCase: getCurrentStock,
      validateAndApplyCouponUseCase: validateCoupon,
      getOrderPreviewUseCase: getOrderPreview,
    );
  });

  tearDown(() => cubit.close());

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  CartItem item(
    String id, {
    String name = 'Manzana',
    int quantity = 1,
    int unitPrice = 2500,
  }) {
    final cartItem = MockCartItem();
    when(() => cartItem.productId).thenReturn(id);
    when(() => cartItem.name).thenReturn(name);
    when(() => cartItem.quantity).thenReturn(quantity);
    when(() => cartItem.unitPrice).thenReturn(unitPrice);
    when(() => cartItem.measurementUnit).thenReturn(MeasurementUnit.piece);
    return cartItem;
  }

  void verifyNoPreview() => verifyNever(
    () => getOrderPreview(
      branchId: any(named: 'branchId'),
      items: any(named: 'items'),
      deliveryMethod: any(named: 'deliveryMethod'),
      couponId: any(named: 'couponId'),
      customerLatitude: any(named: 'customerLatitude'),
      customerLongitude: any(named: 'customerLongitude'),
    ),
  );

  group('ajustes simples', () {
    test('guarda el método de entrega', () {
      cubit.setDeliveryMethod(DeliveryMethod.pickUp);

      expect(cubit.state.deliveryMethod, DeliveryMethod.pickUp);
    });

    test('guarda el método de pago', () {
      cubit.setPaymentMethod(PaymentMethodType.mercadoPago);

      expect(cubit.state.paymentMethod, PaymentMethodType.mercadoPago);
    });

    test('elige y quita la sucursal activa', () {
      cubit.setActiveBranch('b1');
      expect(cubit.state.branchId, 'b1');

      cubit.clearActiveBranch();
      expect(cubit.state.branchId, isNull);
    });
  });

  group('loadCart', () {
    test('carga los productos guardados', () async {
      final apple = item('p1');
      when(() => getCart.execute()).thenAnswer((_) async => [apple]);

      await cubit.loadCart();

      expect(cubit.state.items, [apple]);
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.errorMessage, isNull);
    });

    test('si falla la lectura local muestra un mensaje', () async {
      when(() => getCart.execute()).thenThrow(Exception('disco'));

      await cubit.loadCart();

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.errorMessage, 'Error al cargar el carrito local.');
    });

    test('sin sucursal no calcula el pedido', () async {
      when(() => getCart.execute()).thenAnswer((_) async => [item('p1')]);

      await cubit.loadCart();

      verifyNoPreview();
    });
  });

  group('addItem', () {
    test('sin sucursal elegida avisa y no consulta el stock', () async {
      final error = await cubit.addItem(item('p1'));

      expect(error, 'Selecciona una sucursal de entrega primero.');
      verifyNever(() => getCurrentStock.execute(any(), any()));
    });

    test(
      'con stock suficiente guarda el producto y recalcula el pedido',
      () async {
        cubit.seed(
          CartState(branchId: 'b1', deliveryMethod: DeliveryMethod.pickUp),
        );
        final apple = item('p1', quantity: 2);
        when(
          () => getCurrentStock.execute('p1', 'b1'),
        ).thenReturn(TaskEither.right(10));

        final error = await cubit.addItem(apple);

        expect(error, isNull);
        expect(cubit.state.items, [apple]);
        expect(cubit.state.processingProductId, isNull);
        verify(() => saveCart.execute([apple])).called(1);

        // Lo que se manda al servidor para calcular el pedido.
        final sent =
            verify(
                  () => getOrderPreview(
                    branchId: 'b1',
                    items: captureAny(named: 'items'),
                    deliveryMethod: 'pick_up',
                    couponId: any(named: 'couponId'),
                    customerLatitude: any(named: 'customerLatitude'),
                    customerLongitude: any(named: 'customerLongitude'),
                  ),
                ).captured.single
                as List;
        expect(sent.single, {
          'product_id': 'p1',
          'quantity': 2,
          'product_name_snapshot': 'Manzana',
          'unit_price_snapshot': 2500,
          'measurement_unit': 'piece',
        });
      },
    );

    test(
      'con más cantidad que stock avisa con el producto y lo disponible',
      () async {
        cubit.seed(CartState(branchId: 'b1'));
        when(
          () => getCurrentStock.execute('p1', 'b1'),
        ).thenReturn(TaskEither.right(3));

        final error = await cubit.addItem(item('p1', quantity: 5));

        expect(
          error,
          'El producto Manzana no tiene suficiente stock. '
          '(Solo hay disponibles: ${MeasurementUnit.piece.format(3)})',
        );
        expect(cubit.state.items, isEmpty);
        verifyNever(() => saveCart.execute(any()));
      },
    );

    test('suma lo que ya hay en el carrito al comprobar el stock', () async {
      cubit.seed(CartState(branchId: 'b1', items: [item('p1', quantity: 2)]));
      when(
        () => getCurrentStock.execute('p1', 'b1'),
      ).thenReturn(TaskEither.right(3));

      // 2 en el carrito + 2 nuevos = 4, y solo hay 3.
      final error = await cubit.addItem(item('p1', quantity: 2));

      expect(error, contains('no tiene suficiente stock'));
      verifyNever(() => saveCart.execute(any()));
    });

    test(
      'si falla la consulta del stock devuelve ese mensaje y libera el producto',
      () async {
        cubit.seed(CartState(branchId: 'b1'));
        when(() => getCurrentStock.execute('p1', 'b1')).thenReturn(
          TaskEither.left(
            const Failure.server(FailureCode.networkConnectionFailed),
          ),
        );

        final error = await cubit.addItem(item('p1'));

        expect(error, 'No hay conexión a internet. Revisa tu red.');
        expect(cubit.state.processingProductId, isNull);
        expect(cubit.state.items, isEmpty);
      },
    );
  });

  group('quitar productos', () {
    test('removeItem guarda el carrito sin ese producto', () async {
      final apple = item('p1');
      final pear = item('p2', name: 'Pera');
      cubit.seed(CartState(items: [apple, pear]));

      await cubit.removeItem('p1');

      expect(cubit.state.items, [pear]);
      expect(cubit.state.processingProductId, isNull);
      verify(() => saveCart.execute([pear])).called(1);
    });

    test('poner la cantidad en cero quita el producto', () async {
      final apple = item('p1');
      final pear = item('p2', name: 'Pera');
      cubit.seed(CartState(items: [apple, pear]));

      await cubit.updateQuantity('p1', 0);

      expect(cubit.state.items, [pear]);
    });

    test(
      'clearCart vacía el carrito y quita el cupón y el descuento',
      () async {
        final coupon = MockCoupon();
        cubit.seed(
          CartState(
            items: [item('p1')],
            appliedCoupon: coupon,
            discountAmount: 500,
          ),
        );

        await cubit.clearCart();

        expect(cubit.state.items, isEmpty);
        expect(cubit.state.appliedCoupon, isNull);
        expect(cubit.state.discountAmount, 0);
        verify(() => clearCart.execute()).called(1);
      },
    );
  });

  group('validateAndApplyCoupon', () {
    CartState withPreview() => CartState(
      items: [item('p1')],
      branchId: 'b1',
      deliveryMethod: DeliveryMethod.pickUp,
      orderPreview: preview,
    );

    test('un código vacío no hace nada', () async {
      cubit.seed(withPreview());

      await cubit.validateAndApplyCoupon('   ');

      verifyNever(
        () => validateCoupon.execute(
          code: any(named: 'code'),
          cartSubtotal: any(named: 'cartSubtotal'),
        ),
      );
    });

    test('sin pedido calculado avisa y no consulta el cupón', () async {
      await cubit.validateAndApplyCoupon('PROMO');

      expect(
        cubit.state.operationError,
        'Selecciona una sucursal de entrega primero.',
      );
    });

    test(
      'un cupón rechazado muestra el mensaje y quita cualquier descuento',
      () async {
        cubit.seed(withPreview());
        when(
          () => validateCoupon.execute(code: 'PROMO', cartSubtotal: 5000),
        ).thenReturn(
          TaskEither.left(const Failure.validation(FailureCode.couponNotFound)),
        );

        await cubit.validateAndApplyCoupon('PROMO');

        expect(
          cubit.state.operationError,
          'Cupón no encontrado. Verifica que el código esté bien escrito.',
        );
        expect(cubit.state.appliedCoupon, isNull);
        expect(cubit.state.discountAmount, 0);
      },
    );

    test(
      'un cupón válido se aplica con el subtotal del pedido y recalcula',
      () async {
        final coupon = MockCoupon();
        when(() => coupon.id).thenReturn('c1');
        cubit.seed(withPreview());
        when(
          () => validateCoupon.execute(code: 'PROMO', cartSubtotal: 5000),
        ).thenReturn(TaskEither.right(coupon));

        await cubit.validateAndApplyCoupon('  PROMO ');
        await flush();

        expect(cubit.state.appliedCoupon, coupon);
        expect(cubit.state.operationSuccessful, isTrue);
        verify(
          () => getOrderPreview(
            branchId: 'b1',
            items: any(named: 'items'),
            deliveryMethod: 'pick_up',
            couponId: 'c1',
            customerLatitude: any(named: 'customerLatitude'),
            customerLongitude: any(named: 'customerLongitude'),
          ),
        ).called(1);
      },
    );
  });

  group('validateAddressCoverage', () {
    final address = MockAddress();

    Branch branch(
      String id, {
      bool active = true,
      double? lat = 1,
      double? lon = 1,
    }) {
      final b = MockBranch();
      when(() => b.id).thenReturn(id);
      when(() => b.active).thenReturn(active);
      when(() => b.latitude).thenReturn(lat);
      when(() => b.longitude).thenReturn(lon);
      return b;
    }

    ShippingConfig config(
      String branchId, {
      double radiusKm = 5,
      bool requireZip = false,
      List<String> zips = const [],
    }) {
      final c = MockShippingConfig();
      when(() => c.branchId).thenReturn(branchId);
      when(() => c.maxRadiusKm).thenReturn(radiusKm);
      when(() => c.requireZipCodeValidation).thenReturn(requireZip);
      when(() => c.allowedZipCodes).thenReturn(zips);
      return c;
    }

    void distance({required double toLat, required double km}) {
      when(
        () => location.calculateDistance(
          lat1: 0.0,
          lon1: 0.0,
          lat2: toLat,
          lon2: toLat,
        ),
      ).thenReturn(km);
    }

    setUp(() {
      when(() => address.latitude).thenReturn(0.0);
      when(() => address.longitude).thenReturn(0.0);
      when(() => address.zipCode).thenReturn('91000');
    });

    test('elige la sucursal más cercana dentro del radio', () {
      final far = branch('far', lat: 1, lon: 1);
      final near = branch('near', lat: 2, lon: 2);
      distance(toLat: 1, km: 4);
      distance(toLat: 2, km: 2);

      final winner = cubit.validateAddressCoverage(
        address: address,
        branches: [far, near],
        configs: [config('far'), config('near')],
      );

      expect(winner, near);
    });

    test('ignora una sucursal inactiva', () {
      final closed = branch('closed', active: false, lat: 1, lon: 1);
      final open = branch('open', lat: 2, lon: 2);
      distance(toLat: 2, km: 4);

      final winner = cubit.validateAddressCoverage(
        address: address,
        branches: [closed, open],
        configs: [config('closed'), config('open')],
      );

      expect(winner, open);
    });

    test('ignora una sucursal sin coordenadas', () {
      final noGps = branch('noGps', lat: null, lon: null);

      final winner = cubit.validateAddressCoverage(
        address: address,
        branches: [noGps],
        configs: [config('noGps')],
      );

      expect(winner, isNull);
    });

    test('ignora una sucursal sin configuración de envío', () {
      final lonely = branch('lonely');

      final winner = cubit.validateAddressCoverage(
        address: address,
        branches: [lonely],
        configs: [config('otra')],
      );

      expect(winner, isNull);
    });

    test('si exige código postal, descarta uno que no está en la lista', () {
      final b = branch('b1');
      distance(toLat: 1, km: 1);

      final winner = cubit.validateAddressCoverage(
        address: address,
        branches: [b],
        configs: [
          config('b1', requireZip: true, zips: ['91001']),
        ],
      );

      expect(winner, isNull);
    });

    test('si exige código postal, acepta uno que sí está en la lista', () {
      final b = branch('b1');
      distance(toLat: 1, km: 1);

      final winner = cubit.validateAddressCoverage(
        address: address,
        branches: [b],
        configs: [
          config('b1', requireZip: true, zips: ['91000']),
        ],
      );

      expect(winner, b);
    });

    test('fuera del radio no hay cobertura', () {
      final b = branch('b1');
      distance(toLat: 1, km: 9);

      final winner = cubit.validateAddressCoverage(
        address: address,
        branches: [b],
        configs: [config('b1', radiusKm: 5)],
      );

      expect(winner, isNull);
    });
  });

  group('cantidades con productos reales', () {
    test(
      'updateQuantity guarda la nueva cantidad y conserva el resto',
      () async {
        cubit.seed(
          CartState(
            items: [
              buildCartItem(quantity: 2),
              buildCartItem(productId: 'p2', name: 'Pera'),
            ],
          ),
        );

        await cubit.updateQuantity('p1', 5);

        expect(cubit.state.items.first.quantity, 5);
        expect(cubit.state.items.last.productId, 'p2');
        expect(cubit.state.processingProductId, isNull);
        verify(() => saveCart.execute(any())).called(1);
      },
    );

    test('updateQuantity de un producto que no está no cambia nada', () async {
      cubit.seed(CartState(items: [buildCartItem()]));

      await cubit.updateQuantity('otro', 5);

      expect(cubit.state.items.single.quantity, 2);
      verifyNever(() => saveCart.execute(any()));
    });

    test('addItem suma la cantidad a un producto que ya estaba', () async {
      cubit.seed(
        CartState(branchId: 'b1', items: [buildCartItem(quantity: 2)]),
      );
      when(
        () => getCurrentStock.execute('p1', 'b1'),
      ).thenReturn(TaskEither.right(10));

      final error = await cubit.addItem(buildCartItem(quantity: 1));

      expect(error, isNull);
      expect(cubit.state.items.single.quantity, 3);
      final saved =
          verify(() => saveCart.execute(captureAny())).captured.single
              as List<CartItem>;
      expect(saved.single.quantity, 3);
    });

    test('addItem permite llegar justo al stock disponible', () async {
      cubit.seed(
        CartState(branchId: 'b1', items: [buildCartItem(quantity: 2)]),
      );
      when(
        () => getCurrentStock.execute('p1', 'b1'),
      ).thenReturn(TaskEither.right(3));

      final error = await cubit.addItem(buildCartItem(quantity: 1));

      expect(error, isNull);
      expect(cubit.state.items.single.quantity, 3);
    });
  });

  test('reset deja el carrito como nuevo y borra lo guardado', () async {
    cubit.seed(
      CartState(
        items: [item('p1')],
        branchId: 'b1',
        selectedAddress: MockAddress(),
        appliedCoupon: MockCoupon(),
        discountAmount: 300,
        deliveryMethod: DeliveryMethod.homeDelivery,
        paymentMethod: PaymentMethodType.mercadoPago,
      ),
    );

    await cubit.reset();

    expect(cubit.state, const CartState());
    verify(() => clearCart.execute()).called(1);
  });
}

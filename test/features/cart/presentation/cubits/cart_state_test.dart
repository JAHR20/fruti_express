import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/enums/delivery_method.dart';
import 'package:fruti_express_jahr_admin/core/enums/payment_method_type.dart';
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_state.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';

import '../../../../helpers/fakes.dart';

void main() {
  test('un carrito nuevo está vacío y paga en efectivo por defecto', () {
    const state = CartState();

    expect(state.isEmpty, isTrue);
    expect(state.hasItems, isFalse);
    expect(state.total, 0);
    expect(state.paymentMethod, PaymentMethodType.cashOnDelivery);
    expect(state.hasDeliveryMethod, isFalse);
  });

  test('el total suma el subtotal de cada producto, con cualquier unidad', () {
    final state = CartState(
      items: [
        buildCartItem(quantity: 2, unitPrice: 2500), // 5000
        buildCartItem(
          productId: 'p2',
          name: 'Plátano',
          quantity: 500,
          unitPrice: 3000,
          measurementUnit: MeasurementUnit.gram,
        ), // 1500
      ],
    );

    expect(state.total, 6500);
    expect(state.itemCount, 2);
    expect(state.hasItems, isTrue);
  });

  test('distingue entrega a domicilio y recoger en sucursal', () {
    const home = CartState(deliveryMethod: DeliveryMethod.homeDelivery);
    const pickUp = CartState(deliveryMethod: DeliveryMethod.pickUp);

    expect(home.isHomeDelivery, isTrue);
    expect(home.isPickup, isFalse);
    expect(pickUp.isPickup, isTrue);
    expect(pickUp.isHomeDelivery, isFalse);
    expect(pickUp.hasDeliveryMethod, isTrue);
  });
}
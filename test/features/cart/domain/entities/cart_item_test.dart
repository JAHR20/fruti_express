import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/cart/domain/entities/cart_item.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';

import '../../../../helpers/fakes.dart';

void main() {
  group('subtotal', () {
    test('por pieza: cantidad por precio', () {
      final item = buildCartItem(quantity: 3, unitPrice: 2500);

      expect(item.subtotal, 7500);
    });

    test('por gramo: el precio es por kilo', () {
      final item = buildCartItem(
        quantity: 250,
        unitPrice: 3000,
        measurementUnit: MeasurementUnit.gram,
      );

      expect(item.subtotal, 750);
    });

    test('por mililitro: el precio es por litro', () {
      final item = buildCartItem(
        quantity: 500,
        unitPrice: 2000,
        measurementUnit: MeasurementUnit.milliliter,
      );

      expect(item.subtotal, 1000);
    });

    test('redondea al centavo más cercano', () {
      final exact = buildCartItem(
        quantity: 333,
        unitPrice: 1000,
        measurementUnit: MeasurementUnit.gram,
      );
      final half = buildCartItem(
        quantity: 1,
        unitPrice: 1500,
        measurementUnit: MeasurementUnit.gram,
      );

      expect(exact.subtotal, 333);
      expect(half.subtotal, 2); // 1.5 centavos sube a 2
    });

    test('cantidad cero da cero', () {
      expect(buildCartItem(quantity: 0).subtotal, 0);
    });
  });

  group('JSON (lo que se guarda en el teléfono)', () {
    test('ida y vuelta conserva todos los datos', () {
      final original = buildCartItem(
        quantity: 250,
        unitPrice: 3000,
        measurementUnit: MeasurementUnit.gram,
      ).copyWith(imageUrl: 'https://img/p1.jpg');

      final restored = CartItem.fromJson(original.toJson());

      expect(restored, original);
    });

    test('sin imagen también se conserva', () {
      final original = buildCartItem();

      expect(CartItem.fromJson(original.toJson()), original);
    });
  });
}
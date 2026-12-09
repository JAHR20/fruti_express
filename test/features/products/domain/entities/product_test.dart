import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fakes.dart';

void main() {
  test('calcula el porcentaje de descuento', () {
    final product = buildProduct().copyWith(comparisonPrice: 3000);

    expect(product.hasDiscount, isTrue);
    expect(product.discountPercentage, 17);
  });

  test('no hay descuento sin un precio anterior mayor', () {
    for (final comparison in [null, 2500, 2000]) {
      final product = buildProduct().copyWith(comparisonPrice: comparison);

      expect(product.hasDiscount, isFalse);
      expect(product.discountPercentage, 0);
    }
  });
}
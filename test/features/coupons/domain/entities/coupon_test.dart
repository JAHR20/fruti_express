import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final now = DateTime.now();

  group('isValidNow', () {
    test('un cupón activo y dentro de fechas es válido', () {
      expect(buildCoupon().isValidNow, isTrue);
    });

    test('un cupón desactivado no es válido', () {
      expect(buildCoupon(isActive: false).isValidNow, isFalse);
    });

    test('un cupón que todavía no empieza no es válido', () {
      final coupon = buildCoupon(validFrom: now.add(const Duration(days: 1)));

      expect(coupon.isValidNow, isFalse);
    });

    test('un cupón vencido no es válido', () {
      final coupon = buildCoupon(
        validFrom: now.subtract(const Duration(days: 10)),
        validUntil: now.subtract(const Duration(days: 1)),
      );

      expect(coupon.isValidNow, isFalse);
    });

    test('un cupón que vence en el futuro sí es válido', () {
      final coupon = buildCoupon(validUntil: now.add(const Duration(days: 1)));

      expect(coupon.isValidNow, isTrue);
    });

    test('sin fecha de fin no vence', () {
      expect(buildCoupon(validUntil: null).isValidNow, isTrue);
    });

    test('con el límite de usos alcanzado no es válido', () {
      final coupon = buildCoupon(usageLimit: 5, usedCount: 5);

      expect(coupon.isValidNow, isFalse);
    });

    test('con usos por debajo del límite sí es válido', () {
      final coupon = buildCoupon(usageLimit: 5, usedCount: 4);

      expect(coupon.isValidNow, isTrue);
    });

    test('sin límite de usos nunca se agota', () {
      final coupon = buildCoupon(usageLimit: null, usedCount: 9999);

      expect(coupon.isValidNow, isTrue);
    });
  });

  group('isApplicableForAmount', () {
    final coupon = buildCoupon(minPurchaseAmount: 20000);

    test('por debajo del mínimo no aplica', () {
      expect(coupon.isApplicableForAmount(19999), isFalse);
    });

    test('justo en el mínimo sí aplica', () {
      expect(coupon.isApplicableForAmount(20000), isTrue);
    });

    test('por encima del mínimo aplica', () {
      expect(coupon.isApplicableForAmount(35000), isTrue);
    });

    test('sin mínimo, aplica siempre', () {
      expect(buildCoupon(minPurchaseAmount: 0).isApplicableForAmount(0), isTrue);
    });
  });
}
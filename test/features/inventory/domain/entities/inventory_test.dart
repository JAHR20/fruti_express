import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

class _MockProduct extends Mock implements Product {}

void main() {
  late _MockProduct product;

  setUp(() {
    product = _MockProduct();
    when(() => product.currentPrice).thenReturn(2500);
    when(() => product.hasDiscount).thenReturn(true);
  });

  test('usa el precio del producto si no hay precio local', () {
    final inventory = buildInventory();

    expect(inventory.finalPrice(product), 2500);
    expect(inventory.hasGlobalDiscount(product), isTrue);
  });

  test('el precio local tiene prioridad sobre el descuento', () {
    final inventory = buildInventory(localPrice: 3000);

    expect(inventory.finalPrice(product), 3000);
    expect(inventory.hasGlobalDiscount(product), isFalse);
  });

  test('el stock es crítico con 5 o menos', () {
    expect(buildInventory(availableStock: 5).isCriticalStock(product), isTrue);
    expect(buildInventory(availableStock: 6).isCriticalStock(product), isFalse);
  });
}
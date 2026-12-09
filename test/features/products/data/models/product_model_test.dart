import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/products/data/models/product_model.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final product = buildProduct().copyWith(comparisonPrice: 3000);
  final json = ProductModelX.fromDomain(product).toJson();

  test('convierte a JSON y de regreso', () {
    expect(ProductModel.fromJson(json).toDomain(), product);
  });

  test('usa las columnas de la tabla y no manda el stock', () {
    expect(json['current_price'], 2500);
    expect(json['compare_at_price'], 3000);
    expect(json.containsKey('stock'), isFalse);
  });

  final stocks = <String, Map<String, dynamic>>{
    'una lista de inventario': {
      'inventory': [
        {'available_stock': 7},
      ],
    },
    'un objeto de inventario': {
      'inventory': {'available_stock': 7},
    },
    'la columna directa': {'available_stock': 7},
  };
  stocks.forEach((origen, extra) {
    test('lee el stock de $origen', () {
      expect(ProductModel.fromJson({...json, ...extra}).stock, 7);
    });
  });

  test('el stock es 0 si no viene', () {
    expect(ProductModel.fromJson(json).stock, 0);
  });
}
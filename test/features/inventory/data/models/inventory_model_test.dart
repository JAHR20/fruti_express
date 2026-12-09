import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/inventory/data/models/inventory_model.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final json = <String, dynamic>{
    'product_id': 'p1',
    'branch_id': 'b1',
    'available_stock': 10,
    'reserved_stock': 2,
    'local_price': 3000,
    'updated_at': '2026-01-01T00:00:00.000Z',
  };

  test('lee y escribe las columnas de la base de datos', () {
    expect(InventoryModel.fromJson(json).toJson(), json);
  });

  test('convierte de entidad a modelo y de regreso', () {
    final inventory = buildInventory(localPrice: 3000);

    expect(InventoryModelX.fromDomain(inventory).toDomain(), inventory);
  });
}
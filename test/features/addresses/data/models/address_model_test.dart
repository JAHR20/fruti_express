import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/addresses/data/models/address_model.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final json = <String, dynamic>{
    'id': 'a1',
    'user_id': 'u1',
    'alias': 'Casa',
    'street': 'Juárez',
    'exterior_number': '10',
    'interior_number': '2',
    'neighborhood': 'Centro',
    'zip_code': '64000',
    'municipality': 'Monterrey',
    'state': 'Nuevo León',
    'references_text': 'Portón',
    'is_primary': true,
    'created_at': '2026-01-01T00:00:00.000Z',
    'updated_at': null,
    'latitude': 25.68,
    'longitude': -100.31,
  };

  test('lee y escribe las columnas de la base de datos', () {
    expect(AddressModel.fromJson(json).toJson(), json);
  });

  test('is_primary es false si no viene', () {
    final model = AddressModel.fromJson({...json}..remove('is_primary'));

    expect(model.isMain, isFalse);
  });

  test('convierte de entidad a modelo y de regreso sin perder datos', () {
    final address = buildAddress().copyWith(
      interiorNumber: '2',
      references: 'Portón',
      isMain: true,
      updatedAt: DateTime(2026, 2),
    );

    expect(AddressModelX.fromDomain(address).toDomain(), address);
  });
}
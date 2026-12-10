import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/branches/data/models/branch_model.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final json = <String, dynamic>{
    'id': 'b1',
    'name': 'Centro',
    'street': 'Juárez',
    'exterior_number': '10',
    'zip_code': '64000',
    'neighborhood': 'Centro',
    'municipality': 'Monterrey',
    'state': 'Nuevo León',
    'latitude': 25.68,
    'longitude': -100.31,
    'is_active': true,
    'created_at': '2026-01-01T00:00:00.000Z',
    'updated_at': null,
  };

  test('lee y escribe las columnas de la base de datos', () {
    expect(BranchModel.fromJson(json).toJson(), json);
  });

  test('las coordenadas pueden venir vacías', () {
    final model = BranchModel.fromJson({
      ...json,
      'latitude': null,
      'longitude': null,
    });

    expect(model.latitude, isNull);
    expect(model.toDomain().longitude, isNull);
  });

  test('convierte de entidad a modelo y de regreso', () {
    final branch = buildBranch().copyWith(updateDate: DateTime(2026, 2));

    expect(BranchModelX.fromDomain(branch).toDomain(), branch);
  });
}
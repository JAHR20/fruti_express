import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/categories/data/models/category_model.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final json = <String, dynamic>{
    'id': 'cat1',
    'name': 'Frutas',
    'description': 'Frutas de temporada',
    'image_url': null,
    'is_active': true,
    'parent_category_id': null,
    'created_at': '2026-01-01T00:00:00.000Z',
    'updated_at': null,
  };

  test('lee y escribe las columnas de la base de datos', () {
    expect(CategoryModel.fromJson(json).toJson(), json);
  });

  test('convierte de entidad a modelo y de regreso', () {
    final category = buildCategory(parentCategoryId: 'root').copyWith(
      description: 'Frutas de temporada',
      imageUrl: 'url',
      updatedAt: DateTime(2026, 2),
    );

    expect(CategoryModelX.fromDomain(category).toDomain(), category);
  });
}
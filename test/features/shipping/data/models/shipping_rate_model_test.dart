import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/models/shipping_rate_model.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final rate = buildShippingRate();
  final model = ShippingRateModel.fromEntity(rate);

  test('convierte de entidad a JSON y de regreso', () {
    expect(ShippingRateModel.fromJson(model.toJson()).toEntity(), rate);
  });

  test('toJsonForInsert no manda id ni created_at', () {
    expect(model.toJsonForInsert(), {
      'branch_id': 'b1',
      'name': 'Zona r1',
      'min_distance_km': 0,
      'max_distance_km': 3,
      'cost': 2000,
      'is_active': true,
    });
  });
}
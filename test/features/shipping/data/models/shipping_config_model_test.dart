import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/models/shipping_config_model.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final config = buildShippingConfig(minAmountForFreeShipping: 50000);
  final model = ShippingConfigModel.fromEntity(config);

  test('lee los códigos postales de branch_coverage', () {
    final result = ShippingConfigModel.fromSupabase({
      ...model.toJson(),
      'branch_coverage': [
        {'zip_code': '64000'},
        {'zip_code': 64010},
      ],
    });

    expect(result.allowedZipCodes, ['64000', '64010']);
  });

  test('sin branch_coverage la lista queda vacía', () {
    final result = ShippingConfigModel.fromSupabase(model.toJson());

    expect(result.toEntity(), config);
  });

  test('toJsonForInsert solo manda las columnas de la tabla', () {
    expect(model.toJsonForInsert(), {
      'branch_id': 'b1',
      'strategy': config.strategy.name,
      'max_radius_km': 6,
      'is_active': true,
      'require_zip_code_validation': false,
      'min_amount_for_free_shipping': 50000,
    });
  });
}
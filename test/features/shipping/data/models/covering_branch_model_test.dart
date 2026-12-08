import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/models/covering_branch_model.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/covering_branch.dart';

void main() {
  test('lee la respuesta del servidor', () {
    final model = CoveringBranchModel.fromJson({
      'branch_id': 'b1',
      'distance_km': 2,
      'shipping_cost': 2000,
    });

    expect(
      model.toEntity(),
      const CoveringBranch(branchId: 'b1', distanceKm: 2, shippingCost: 2000),
    );
  });
}
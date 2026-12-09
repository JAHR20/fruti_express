import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/mixins/inventory_validations.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';

import '../../../../helpers/mocks.dart';

class _Validator with InventoryValidations {}

void main() {
  final validator = _Validator();

  test('acepta una cantidad positiva', () async {
    final result = await validator.validateQuantity(1).run();

    expect(result.isRight(), isTrue);
  });

  test('rechaza cero y negativos', () async {
    for (final quantity in [0, -1]) {
      final result = await validator.validateQuantity(quantity).run();

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.invalidQuantity),
      );
    }
  });

  test('rechaza a quien no tiene permiso', () async {
    final result = await validator
        .validatePermissions(buildUserWithRole(UserRole.customer), 'b1')
        .run();

    expect(
      result.getLeft().toNullable(),
      const Failure.unauthorized(FailureCode.noPermissionToPerformAction),
    );
  });
}
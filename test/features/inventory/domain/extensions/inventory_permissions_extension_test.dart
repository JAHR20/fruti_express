import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/extensions/inventory_permissions_extension.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('el admin modifica cualquier sucursal', () {
    final user = buildUserWithRole(UserRole.admin);

    expect(user.canModifyInventory('b2'), isTrue);
  });

  test('el encargado solo modifica su sucursal', () {
    final user = buildUserWithRole(UserRole.manager, branchId: 'b1');

    expect(user.canModifyInventory('b1'), isTrue);
    expect(user.canModifyInventory('b2'), isFalse);
  });

  test('un cliente no puede modificar', () {
    final user = buildUserWithRole(UserRole.customer, branchId: 'b1');

    expect(user.canModifyInventory('b1'), isFalse);
  });
}
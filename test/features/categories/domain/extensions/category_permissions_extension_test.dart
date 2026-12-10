import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/extensions/category_permissions_extension.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  final admin = buildUserWithRole(UserRole.admin);
  final customer = buildUserWithRole(UserRole.customer);

  test('solo el admin crea, edita y desactiva', () {
    expect(admin.canCreateCategory, isTrue);
    expect(admin.canEditCategory, isTrue);
    expect(admin.canDeactivateCategory, isTrue);
    expect(customer.canCreateCategory, isFalse);
    expect(customer.canEditCategory, isFalse);
    expect(customer.canDeactivateCategory, isFalse);
  });

  test('el admin ve las categorías inactivas', () {
    expect(admin.canViewCategory(buildCategory(isActive: false)), isTrue);
  });

  test('el cliente solo ve las activas', () {
    expect(customer.canViewCategory(buildCategory()), isTrue);
    expect(customer.canViewCategory(buildCategory(isActive: false)), isFalse);
  });
}
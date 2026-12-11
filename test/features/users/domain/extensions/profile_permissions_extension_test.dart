import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/extensions/profile_permissions_extension.dart';

import '../../../../helpers/fakes.dart';

void main() {
  AppUser userOf(UserRole role, {String? branchId}) =>
      buildAppUser(role: role, branchId: branchId);

  test('cada rol se identifica solo como el suyo', () {
    expect(userOf(UserRole.admin).isAdmin, isTrue);
    expect(userOf(UserRole.manager).isManager, isTrue);
    expect(userOf(UserRole.deliveryPerson).isDeliveryPerson, isTrue);
    expect(userOf(UserRole.customer).isCustomer, isTrue);
    expect(userOf(UserRole.customer).isAdmin, isFalse);
    expect(userOf(UserRole.admin).isManager, isFalse);
  });

  test('el personal es el admin y el encargado', () {
    for (final role in UserRole.values) {
      expect(
        userOf(role).isStaff,
        role == UserRole.admin || role == UserRole.manager,
        reason: '$role',
      );
    }
  });

  final adminOnly = <String, bool Function(AppUser)>{
    'gestionar el catálogo': (u) => u.canManageCatalog,
    'gestionar los cupones': (u) => u.canManageCoupons,
    'crear sucursales': (u) => u.canCreateBranch,
    'nombrar encargados': (u) => u.canMakeUserManager,
    'nombrar administradores': (u) => u.canMakeUserAdmin,
  };
  adminOnly.forEach((name, check) {
    test('solo el admin puede $name', () {
      for (final role in UserRole.values) {
        expect(check(userOf(role)), role == UserRole.admin, reason: '$role');
      }
    });
  });

  final staffOnly = <String, bool Function(AppUser)>{
    'gestionar el inventario': (u) => u.canManageInventory,
    'gestionar los pedidos': (u) => u.canManageOrders,
    'gestionar los usuarios': (u) => u.canManageUsers,
    'gestionar los banners': (u) => u.canManageBanners,
    'reactivar usuarios': (u) => u.canReactivateUser,
    'nombrar repartidores': (u) => u.canMakeUserDeliveryPerson,
  };
  staffOnly.forEach((name, check) {
    test('solo el personal puede $name', () {
      for (final role in UserRole.values) {
        expect(
          check(userOf(role)),
          role == UserRole.admin || role == UserRole.manager,
          reason: '$role',
        );
      }
    });
  });

  group('canDeactivateReactivateUser', () {
    test('el admin puede con cualquier usuario', () {
      final admin = userOf(UserRole.admin);

      for (final role in UserRole.values) {
        expect(
          admin.canDeactivateReactivateUser(userOf(role, branchId: 'b2')),
          isTrue,
          reason: '$role',
        );
      }
    });

    test('el encargado puede con los repartidores de su sucursal', () {
      final manager = userOf(UserRole.manager, branchId: 'b1');
      final courier = userOf(UserRole.deliveryPerson, branchId: 'b1');

      expect(manager.canDeactivateReactivateUser(courier), isTrue);
    });

    test('el encargado no puede con repartidores de otra sucursal', () {
      final manager = userOf(UserRole.manager, branchId: 'b1');
      final courier = userOf(UserRole.deliveryPerson, branchId: 'b2');

      expect(manager.canDeactivateReactivateUser(courier), isFalse);
    });

    test('el encargado no puede con otros roles de su sucursal', () {
      final manager = userOf(UserRole.manager, branchId: 'b1');

      for (final role in [
        UserRole.admin,
        UserRole.manager,
        UserRole.customer,
      ]) {
        expect(
          manager.canDeactivateReactivateUser(userOf(role, branchId: 'b1')),
          isFalse,
          reason: '$role',
        );
      }
    });

    test('el repartidor y el cliente no pueden con nadie', () {
      final target = userOf(UserRole.deliveryPerson, branchId: 'b1');

      for (final role in [UserRole.deliveryPerson, UserRole.customer]) {
        expect(
          userOf(role, branchId: 'b1').canDeactivateReactivateUser(target),
          isFalse,
          reason: '$role',
        );
      }
    });
  });

  group('canAssignDeliveryPersonToBranch', () {
    test('el admin puede en cualquier sucursal', () {
      expect(
        userOf(UserRole.admin).canAssignDeliveryPersonToBranch('b2'),
        isTrue,
      );
    });

    test('el encargado solo en su sucursal', () {
      final manager = userOf(UserRole.manager, branchId: 'b1');

      expect(manager.canAssignDeliveryPersonToBranch('b1'), isTrue);
      expect(manager.canAssignDeliveryPersonToBranch('b2'), isFalse);
    });

    test('el repartidor y el cliente no pueden', () {
      for (final role in [UserRole.deliveryPerson, UserRole.customer]) {
        expect(
          userOf(role, branchId: 'b1').canAssignDeliveryPersonToBranch('b1'),
          isFalse,
          reason: '$role',
        );
      }
    });
  });
}
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';

extension UserPermissions on AppUser {
  // Roles
  bool get isAdmin => role == UserRole.admin;
  bool get isManager => role == UserRole.manager;
  bool get isDeliveryPerson => role == UserRole.deliveryPerson;
  bool get isCustomer => role == UserRole.customer;

  bool get isStaff => isAdmin || isManager;

  // Permissions
  bool get canManageCatalog => isAdmin;

  bool get canManageInventory => isStaff;

  bool get canManageCoupons => isAdmin;

  bool get canManageOrders => isStaff;

  bool get canManageUsers => isStaff;

  bool get canManageBanners => isAdmin;

  bool get canCreateBranch => isAdmin;

  // Actions
  bool canDeactivateReactivateUser(AppUser target) {
    if (isAdmin) return true;
    if (isManager && target.isDeliveryPerson && branchId == target.branchId) {
      return true;
    }
    return false;
  }

  /// El encargado solo desactiva clientes; que el cliente tenga pedidos en su
  /// sucursal lo valida el servidor.
  bool canDeactivateCustomer(AppUser target) => isManager && target.isCustomer;

    bool get canReactivateUser => isAdmin;

  bool canAssignDeliveryPersonToBranch(String targetBranchId) => isAdmin;

  bool get canMakeUserDeliveryPerson => isAdmin;

  bool get canMakeUserManager => isAdmin;

  bool get canMakeUserAdmin => isAdmin;
}

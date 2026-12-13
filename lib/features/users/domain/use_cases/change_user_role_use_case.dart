import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/extensions/profile_permissions_extension.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/repositories/user_repository.dart';

class ChangeUserRoleUseCase {
  final UserRepository repository;

  ChangeUserRoleUseCase(this.repository);

  ResultTask<AppUser> execute({
    required AppUser currentUser,
    required String targetUserId,
    required UserRole newRole,
    String? assignedBranchId,
  }) {
    return TaskEither.Do(($) async {
      await $(_validatePermissions(currentUser));

      final targetUser = await $(repository.getById(targetUserId));

      await $(_validateLastAdmin(targetUser, newRole));

      final updatedUser = await $(
        _processRoleChange(
          target: targetUser,
          newRole: newRole,
          branchId: assignedBranchId,
        ),
      );

      return await $(
        repository.changeRole(
          id: updatedUser.id,
          newRole: updatedUser.role,
          branchId: updatedUser.branchId,
        ),
      );
    });
  }

  /// Solo el administrador cambia roles; el servidor también lo exige.
  ResultTask<Unit> _validatePermissions(AppUser editor) => editor.isAdmin
      ? TaskEither.right(unit)
      : TaskEither.left(
          const Failure.unauthorized(FailureCode.onlyAdminCanAssignRole),
        );

  /// Siempre debe quedar al menos un administrador activo.
  ResultTask<Unit> _validateLastAdmin(AppUser target, UserRole newRole) {
    if (target.isAdmin && target.active && newRole != UserRole.admin) {
      return repository.countActiveAdmins().flatMap(
        (total) => total > 1
            ? TaskEither.right(unit)
            : TaskEither.left(
                const Failure.validation(FailureCode.mustHaveOneActiveAdmin),
              ),
      );
    }
    return TaskEither.right(unit);
  }

  ResultTask<AppUser> _processRoleChange({
    required AppUser target,
    required UserRole newRole,
    String? branchId,
  }) {
    switch (newRole) {
      case UserRole.admin:
      case UserRole.customer:
        return TaskEither.right(target.copyWith(role: newRole, branchId: null));
      case UserRole.manager:
        return _assignManager(target, branchId);
      case UserRole.deliveryPerson:
        return _assignDeliveryPerson(target, branchId);
    }
  }

  ResultTask<AppUser> _assignManager(AppUser target, String? branchId) {
    if (branchId == null) {
      return TaskEither.left(
        const Failure.validation(FailureCode.branchMustBeSpecified),
      );
    }

    return repository
        .managerExistsInBranch(branchId)
        .flatMap(
          (exists) => exists
              ? TaskEither.left(
                  const Failure.alreadyExists(FailureCode.branchAlreadyHasManager),
                )
              : TaskEither.right(
                  target.copyWith(role: UserRole.manager, branchId: branchId),
                ),
        );
  }

  ResultTask<AppUser> _assignDeliveryPerson(AppUser target, String? branchId) {
    if (branchId == null) {
      return TaskEither.left(
        const Failure.validation(FailureCode.branchMissingForDeliveryPerson),
      );
    }

    return TaskEither.right(
      target.copyWith(role: UserRole.deliveryPerson, branchId: branchId),
    );
  }
}
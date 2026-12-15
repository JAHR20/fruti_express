import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/extensions/profile_permissions_extension.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/repositories/user_repository.dart';

class DeactivateCustomerUseCase {
  final UserRepository repository;

  DeactivateCustomerUseCase(this.repository);

  ResultTask<Unit> execute({
    required AppUser currentUser,
    required AppUser target,
    required String reason,
  }) {
    if (!currentUser.canDeactivateCustomer(target)) {
      return TaskEither.left(
        const Failure.unauthorized(FailureCode.noPermissionToPerformAction),
      );
    }

    final cleanReason = reason.trim();
    if (cleanReason.isEmpty) {
      return TaskEither.left(
        const Failure.validation(FailureCode.deactivationReasonRequired),
      );
    }

    if (!target.active) {
      return TaskEither.left(
        const Failure.validation(FailureCode.userAlreadyDeactivated),
      );
    }

    return repository.deactivateCustomer(id: target.id, reason: cleanReason);
  }
}
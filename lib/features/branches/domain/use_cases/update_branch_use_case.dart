import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/mixins/branch_validations.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/repositories/branch_repository.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/extensions/profile_permissions_extension.dart';

class UpdateBranchUseCase with BranchValidations {
  final BranchRepository repository;

  UpdateBranchUseCase(this.repository);

  ResultTask<Branch> execute({
    required AppUser currentUser,
    required Branch modifiedBranch,
  }) {
    final cleanName = modifiedBranch.name.trim();

    return TaskEither.Do(($) async {
      if (!currentUser.isAdmin) {
        return await $(
          TaskEither.left(
            const Failure.unauthorized(FailureCode.noPermissionToPerformAction),
          ),
        );
      }

      final original = await $(repository.getById(modifiedBranch.id));
      if (original == null) {
        return await $(
          TaskEither.left(const Failure.notFound(FailureCode.branchNotFound)),
        );
      }

      await $(
        validateRequiredFields([
          cleanName,
          modifiedBranch.street,
          modifiedBranch.exteriorNumber,
          modifiedBranch.postalCode,
          modifiedBranch.neighborhood,
          modifiedBranch.municipality,
          modifiedBranch.state,
        ]),
      );
      await $(
        validateCoordinates(modifiedBranch.latitude, modifiedBranch.longitude),
      );

      if (original.name != cleanName) {
        await $(
          validateUniqueName(repository, cleanName, excludingId: original.id),
        );
      }

      return await $(repository.update(modifiedBranch));
    });
  }
}
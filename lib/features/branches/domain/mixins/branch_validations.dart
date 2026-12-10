import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/repositories/branch_repository.dart';

mixin BranchValidations {
  ResultTask<Unit> validateRequiredFields(List<String> values) =>
      values.every((value) => value.trim().isNotEmpty)
      ? TaskEither.right(unit)
      : TaskEither.left(
          const Failure.validation(FailureCode.missingRequiredFields),
        );

  ResultTask<Unit> validateCoordinates(double? latitude, double? longitude) =>
      latitude != null && longitude != null
      ? TaskEither.right(unit)
      : TaskEither.left(
          const Failure.validation(FailureCode.locationCoordinatesRequired),
        );

  ResultTask<Unit> validateUniqueName(
    BranchRepository repository,
    String name, {
    String? excludingId,
  }) => repository
      .getByName(name)
      .flatMap(
        (existing) => existing == null || existing.id == excludingId
            ? TaskEither.right(unit)
            : TaskEither.left(
                const Failure.alreadyExists(
                  FailureCode.branchNameAlreadyExists,
                ),
              ),
      );
}
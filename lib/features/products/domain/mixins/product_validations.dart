import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/repositories/category_repository.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/repositories/product_repository.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/extensions/profile_permissions_extension.dart';

mixin ProductValidations {
  ResultTask<Unit> validatePermissions(AppUser user) => user.canManageCatalog
      ? TaskEither.right(unit)
      : TaskEither.left(
          const Failure.unauthorized(FailureCode.noPermissionToPerformAction),
        );

  ResultTask<Unit> validateName(String name) => name.isNotEmpty
      ? TaskEither.right(unit)
      : TaskEither.left(
          const Failure.validation(FailureCode.invalidProductName),
        );

  ResultTask<Unit> validatePrices(int current, int? comparison) =>
      current > 0 && (comparison == null || comparison >= current)
      ? TaskEither.right(unit)
      : TaskEither.left(const Failure.validation(FailureCode.invalidPrices));

  ResultTask<Unit> validateCategory(CategoryRepository categories, String id) =>
      categories
          .getById(id)
          .flatMap(
            (category) => category != null
                ? TaskEither.right(unit)
                : TaskEither.left(
                    const Failure.validation(FailureCode.categoryNotFound),
                  ),
          );

  ResultTask<Unit> validateUniqueName(ProductRepository products, String name) =>
      products
          .existsByName(name)
          .flatMap(
            (exists) => exists
                ? TaskEither.left(
                    const Failure.alreadyExists(
                      FailureCode.productNameAlreadyExists,
                    ),
                  )
                : TaskEither.right(unit),
          );
}
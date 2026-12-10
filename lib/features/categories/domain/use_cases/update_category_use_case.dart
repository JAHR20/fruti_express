import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/entities/category.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/extensions/category_permissions_extension.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/repositories/category_repository.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';

class UpdateCategoryUseCase {
  final CategoryRepository repository;

  UpdateCategoryUseCase(this.repository);
  static const _maxDepth = 50;
  ResultTask<Category> execute({
    required AppUser currentUser,
    required String categoryId,
    String? name,
    String? description,
    String? imageUrl,
    String? parentCategoryId,
    bool clearParent = false,
    bool? isActive,
  }) {
    return TaskEither.Do(($) async {
      await $(_validatePermissions(currentUser));

      final original = await $(repository.getById(categoryId));
      if (original == null) {
        return await $(
          TaskEither.left(const Failure.notFound(FailureCode.categoryNotFound)),
        );
      }

      final newName = name?.trim();
      if (newName != null) {
        await $(_validateName(newName));
        if (newName != original.name) {
          await $(_validateUniqueName(newName, categoryId));
        }
      }

      if (!clearParent &&
          parentCategoryId != null &&
          parentCategoryId != original.parentCategoryId) {
        await $(_validateParentRelation(parentCategoryId, categoryId));
      }

      if (isActive == false && original.isActive) {
        await $(_validateSubcategoriesIntegrity(categoryId));
      }

      final updated = original.copyWith(
        name: newName ?? original.name,
        description: description,
        imageUrl: imageUrl ?? original.imageUrl,
        parentCategoryId: clearParent
            ? null
            : (parentCategoryId ?? original.parentCategoryId),
        isActive: isActive ?? original.isActive,
      );

      await $(repository.update(updated));

      return updated;
    });
  }

  ResultTask<Unit> _validatePermissions(AppUser user) =>
      user.canEditCategory
      ? TaskEither.right(unit)
      : TaskEither.left(
          const Failure.unauthorized(FailureCode.noPermissionToPerformAction),
        );

  ResultTask<Unit> _validateName(String name) => name.isEmpty
      ? TaskEither.left(
          const Failure.validation(FailureCode.invalidCategoryName),
        )
      : TaskEither.right(unit);

  ResultTask<Unit> _validateUniqueName(String name, String currentId) =>
      repository
          .getByName(name)
          .flatMap(
            (existing) => (existing != null && existing.id != currentId)
                ? TaskEither.left(
                    const Failure.alreadyExists(
                      FailureCode.categoryNameAlreadyExists,
                    ),
                  )
                : TaskEither.right(unit),
          );

  ResultTask<Unit> _validateParentRelation(String parentId, String currentId) {
    if (parentId == currentId) {
      return TaskEither.left(
        const Failure.validation(FailureCode.categoryCannotBeItsOwnParent),
      );
    }

    return TaskEither.Do(($) async {
      String? cursor = parentId;

      for (var depth = 0; cursor != null && depth < _maxDepth; depth++) {
        final node = await $(repository.getById(cursor));

        if (node == null) {
          if (depth == 0) {
            return await $(
              TaskEither<Failure, Unit>.left(
                const Failure.validation(FailureCode.parentCategoryNotFound),
              ),
            );
          }
          return unit;
        }

        if (node.parentCategoryId == currentId) {
          return await $(
            TaskEither<Failure, Unit>.left(
              const Failure.validation(
                FailureCode.categoryCannotBeItsOwnParent,
              ),
            ),
          );
        }

        cursor = node.parentCategoryId;
      }

      return unit;
    });
  }

  ResultTask<Unit> _validateSubcategoriesIntegrity(String id) => repository
      .getByParentCategory(id)
      .flatMap(
        (subcategories) => subcategories.any((c) => c.isActive)
            ? TaskEither.left(
                const Failure.validation(
                  FailureCode.categoryHasActiveSubcategories,
                ),
              )
            : TaskEither.right(unit),
      );
}
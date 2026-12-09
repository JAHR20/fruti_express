import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/repositories/category_repository.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/entities/product.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/mixins/product_validations.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/repositories/product_repository.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';

class UpdateProductUseCase with ProductValidations {
  final ProductRepository repository;
  final CategoryRepository categoryRepository;

  UpdateProductUseCase({
    required this.repository,
    required this.categoryRepository,
  });

  ResultTask<Product> execute({
    required AppUser currentUser,
    required String productId,
    required String categoryId,
    required String name,
    String? description,
    required int currentPrice,
    int? comparisonPrice,
    required MeasurementUnit measurementUnit,
    String? imageUrl,
    required bool isActive,
  }) {
    final trimmedName = name.trim();

    return TaskEither.Do(($) async {
      await $(validatePermissions(currentUser));
      await $(validateName(trimmedName));
      await $(validatePrices(currentPrice, comparisonPrice));

      final existingProduct = await $(repository.getById(productId));

      if (existingProduct.categoryId != categoryId) {
        await $(validateCategory(categoryRepository, categoryId));
      }

      if (existingProduct.name != trimmedName) {
        await $(validateUniqueName(repository, trimmedName));
      }

      final updatedProduct = existingProduct.copyWith(
        categoryId: categoryId,
        name: trimmedName,
        description: description,
        currentPrice: currentPrice,
        comparisonPrice: comparisonPrice,
        measurementUnit: measurementUnit,
        imageUrl: imageUrl,
        isActive: isActive,
      );

      return await $(repository.update(updatedProduct));
    });
  }
}
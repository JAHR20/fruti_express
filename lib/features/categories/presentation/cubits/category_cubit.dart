import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fruti_express_jahr_admin/core/utils/failure_translator.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/create_category_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/change_category_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/update_category_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/get_categories_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/get_active_categories_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/upload_category_image_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/presentation/cubits/category_state.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:image_picker/image_picker.dart';

class CategoryCubit extends Cubit<CategoryState> {
  final CreateCategoryUseCase _createCategoryUseCase;
  final ChangeCategoryStatusUseCase _changeCategoryStatusUseCase;
  final UpdateCategoryUseCase _updateCategoryUseCase;
  final GetCategoriesUseCase _getCategoriesUseCase;
  final GetActiveCategoriesUseCase _getActiveCategoriesUseCase;
  final UploadCategoryImageUseCase _uploadCategoryImageUseCase;

  CategoryCubit({
    required CreateCategoryUseCase createCategoryUseCase,
    required ChangeCategoryStatusUseCase changeCategoryStatusUseCase,
    required UpdateCategoryUseCase updateCategoryUseCase,
    required GetCategoriesUseCase getCategoriesUseCase,
    required GetActiveCategoriesUseCase getActiveCategoriesUseCase,
    required UploadCategoryImageUseCase uploadCategoryImageUseCase,
  })  : _uploadCategoryImageUseCase = uploadCategoryImageUseCase,
        _getCategoriesUseCase = getCategoriesUseCase,
        _updateCategoryUseCase = updateCategoryUseCase,
        _changeCategoryStatusUseCase = changeCategoryStatusUseCase,
        _createCategoryUseCase = createCategoryUseCase,
        _getActiveCategoriesUseCase = getActiveCategoriesUseCase,
        super(const CategoryState());

  Future<void> loadCategories(AppUser currentUser) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    final result = await _getCategoriesUseCase.execute().run();

    result.fold(
      (failure) {
        emit(
          state.copyWith(isLoading: false, errorMessage: translateFailure(failure)),
        );
      },
      (list) {
        emit(
          state.copyWith(
            isLoading: false,
            categories: list,
            errorMessage: null,
          ),
        );
      },
    );
  }

  Future<void> loadActiveCategories() async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    final result = await _getActiveCategoriesUseCase.execute().run();

    result.fold(
      (failure) {
        emit(
          state.copyWith(isLoading: false, errorMessage: translateFailure(failure)),
        );
      },
      (categories) {
        emit(
          state.copyWith(
            isLoading: false,
            categories: categories,
            errorMessage: null,
          ),
        );
      },
    );
  }

  Future<void> changeCategoryStatus({
    required AppUser currentUser,
    required String categoryId,
    required bool newState,
  }) async {
    if (state.processingCategoryId != null) return;

    emit(
      state.copyWith(
        processingCategoryId: categoryId,
        operationError: null,
        operationSuccessful: false,
      ),
    );

    final result = await _changeCategoryStatusUseCase
        .execute(
          currentUser: currentUser,
          categoryId: categoryId,
          newState: newState,
        )
        .run();

    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(
        state.copyWith(
          processingCategoryId: null,
          operationError: translateFailure(failure),
        ),
      );
      return;
    }

    emit(state.copyWith(processingCategoryId: null, operationSuccessful: true));
    await loadCategories(currentUser);
  }

  Future<void> createCategory({
    required AppUser currentUser,
    required String name,
    String? description,
    XFile? selectedImage,
    String? parentCategoryId,
  }) async {
    if (state.isSavingOperation) return;

    emit(
      state.copyWith(
        isSavingOperation: true,
        operationError: null,
        operationSuccessful: false,
      ),
    );

    String? finalImageUrl;

    if (selectedImage != null) {
      final uploadResult = await _uploadCategoryImageUseCase
          .execute(file: selectedImage, uniqueIdentifier: name)
          .run();

      final uploadFailure = uploadResult.getLeft().toNullable();
      if (uploadFailure != null) {
        emit(
          state.copyWith(
            isSavingOperation: false,
            operationError:
                'Error al subir imagen: ${translateFailure(uploadFailure)}',
          ),
        );
        return;
      }
      finalImageUrl = uploadResult.getRight().toNullable();
    }

    final result = await _createCategoryUseCase
        .execute(
          currentUser: currentUser,
          name: name,
          description: description,
          imageUrl: finalImageUrl,
          parentCategoryId: parentCategoryId,
        )
        .run();

    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(
        state.copyWith(
          isSavingOperation: false,
          operationError: translateFailure(failure),
        ),
      );
      return;
    }

    emit(state.copyWith(isSavingOperation: false, operationSuccessful: true));
    await loadCategories(currentUser);
  }

  Future<void> updateCategory({
    required AppUser currentUser,
    required String categoryId,
    String? name,
    String? description,
    XFile? selectedImage,
    String? parentCategoryId,
    bool? isActive,
  }) async {
    if (state.processingCategoryId != null) return;

    emit(
      state.copyWith(
        processingCategoryId: categoryId,
        operationError: null,
        operationSuccessful: false,
      ),
    );

    String? finalImageUrl;

    if (selectedImage != null) {
      final identifier = name ?? categoryId;

      final uploadResult = await _uploadCategoryImageUseCase
          .execute(file: selectedImage, uniqueIdentifier: identifier)
          .run();

      final uploadFailure = uploadResult.getLeft().toNullable();
      if (uploadFailure != null) {
        emit(
          state.copyWith(
            processingCategoryId: null,
            operationError:
                'Error al actualizar la imagen: ${translateFailure(uploadFailure)}',
          ),
        );
        return;
      }
      finalImageUrl = uploadResult.getRight().toNullable();
    }

    final result = await _updateCategoryUseCase
        .execute(
          currentUser: currentUser,
          categoryId: categoryId,
          name: name,
          description: description,
          imageUrl: finalImageUrl,
          parentCategoryId: parentCategoryId,
          isActive: isActive,
        )
        .run();

    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(
        state.copyWith(
          processingCategoryId: null,
          operationError: translateFailure(failure),
        ),
      );
      return;
    }

    emit(state.copyWith(processingCategoryId: null, operationSuccessful: true));
    await loadCategories(currentUser);
  }
}
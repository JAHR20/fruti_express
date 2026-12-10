import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/get_active_categories_use_case.dart';
import 'package:fruti_express_jahr_admin/features/categories/domain/use_cases/get_categories_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockCategoryRepository repository;
  final all = [buildCategory()];
  final children = [buildCategory(id: 'cat2', parentCategoryId: 'cat1')];

  setUp(() {
    repository = MockCategoryRepository();
    when(repository.getAll).thenReturn(TaskEither.right(all));
    when(() => repository.getByParentCategory('cat1'))
        .thenReturn(TaskEither.right(children));
    when(repository.getActive).thenReturn(TaskEither.right(all));
  });

  test('sin padre devuelve todas', () async {
    final useCase = GetCategoriesUseCase(repository);

    expect((await useCase.execute().run()).toNullable(), all);
    expect((await useCase.execute(parentId: '').run()).toNullable(), all);
  });

  test('con padre devuelve sus subcategorías', () async {
    final result =
        await GetCategoriesUseCase(repository).execute(parentId: 'cat1').run();

    expect(result.toNullable(), children);
  });

  test('GetActiveCategories devuelve las activas', () async {
    final result = await GetActiveCategoriesUseCase(repository).execute().run();

    expect(result.toNullable(), all);
  });
}
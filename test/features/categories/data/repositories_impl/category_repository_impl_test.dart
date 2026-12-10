import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/categories/data/models/category_model.dart';
import 'package:fruti_express_jahr_admin/features/categories/data/repositories_impl/category_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockCategoryRemoteDataSource dataSource;
  late CategoryRepositoryImpl repository;
  final category = buildCategory();
  final model = CategoryModelX.fromDomain(category);

  setUp(() {
    dataSource = MockCategoryRemoteDataSource();
    repository = CategoryRepositoryImpl(dataSource);
  });

  test('las listas devuelven entidades', () async {
    when(dataSource.getAll).thenAnswer((_) async => [model]);
    when(dataSource.getActive).thenAnswer((_) async => [model]);
    when(() => dataSource.getByParent('root'))
        .thenAnswer((_) async => [model]);

    for (final task in [
      repository.getAll(),
      repository.getActive(),
      repository.getByParentCategory('root'),
    ]) {
      expect((await task.run()).toNullable(), [category]);
    }
  });

  test('getById y getByName devuelven null si no existe', () async {
    when(() => dataSource.getById('cat1')).thenAnswer((_) async => null);
    when(() => dataSource.getByName('Frutas')).thenAnswer((_) async => null);

    final byId = await repository.getById('cat1').run();
    final byName = await repository.getByName('Frutas').run();

    expect(byId.isRight(), isTrue);
    expect(byId.toNullable(), isNull);
    expect(byName.toNullable(), isNull);
  });

  test('getById y getByName devuelven la entidad', () async {
    when(() => dataSource.getById('cat1')).thenAnswer((_) async => model);
    when(() => dataSource.getByName('Frutas')).thenAnswer((_) async => model);

    expect((await repository.getById('cat1').run()).toNullable(), category);
    expect(
      (await repository.getByName('Frutas').run()).toNullable(),
      category,
    );
  });

  test('create y update devuelven la entidad', () async {
    when(() => dataSource.create(model)).thenAnswer((_) async => model);
    when(() => dataSource.update(model)).thenAnswer((_) async => model);

    expect((await repository.create(category).run()).toNullable(), category);
    expect((await repository.update(category).run()).toNullable(), category);
  });

  test('changeStatus llama al datasource', () async {
    when(() => dataSource.changeStatus('cat1', false))
        .thenAnswer((_) async {});

    final result = await repository.changeStatus('cat1', false).run();

    expect(result, right(unit));
  });

  test('watchAll emite entidades', () async {
    when(dataSource.watchAll).thenAnswer((_) => Stream.value([model]));

    final result = await repository.watchAll().first;

    expect(result.toNullable(), [category]);
  });

  test('devuelve Left si el datasource falla', () async {
    when(dataSource.getAll).thenThrow(Exception('sin red'));

    expect((await repository.getAll().run()).isLeft(), isTrue);
  });
}
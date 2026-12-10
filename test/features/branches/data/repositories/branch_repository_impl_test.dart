import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/branches/data/models/branch_model.dart';
import 'package:fruti_express_jahr_admin/features/branches/data/repositories/branch_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockBranchRemoteDatasource datasource;
  late BranchRepositoryImpl repository;
  final branch = buildBranch();
  final model = BranchModelX.fromDomain(branch);

  setUp(() {
    datasource = MockBranchRemoteDatasource();
    repository = BranchRepositoryImpl(datasource);
  });

  test('getAll devuelve entidades', () async {
    when(datasource.getAll).thenAnswer((_) async => [model]);

    final result = await repository.getAll().run();

    expect(result.toNullable(), [branch]);
  });

  test('getById devuelve la entidad', () async {
    when(() => datasource.getById('b1')).thenAnswer((_) async => model);

    final result = await repository.getById('b1').run();

    expect(result.toNullable(), branch);
  });

  test('getById falla si no existe', () async {
    when(() => datasource.getById('b1')).thenAnswer((_) async => null);

    final result = await repository.getById('b1').run();

    expect(result.isLeft(), isTrue);
  });

  test('create y update devuelven la entidad', () async {
    when(() => datasource.create(model)).thenAnswer((_) async => model);
    when(() => datasource.update(model)).thenAnswer((_) async => model);

    expect((await repository.create(branch).run()).toNullable(), branch);
    expect((await repository.update(branch).run()).toNullable(), branch);
  });

  test('getByName y getByPostalCode devuelven null si no hay', () async {
    when(() => datasource.getByName('Centro')).thenAnswer((_) async => null);
    when(() => datasource.getByPostalCode('64000'))
        .thenAnswer((_) async => model);

    final byName = await repository.getByName('Centro').run();
    final byPostalCode = await repository.getByPostalCode('64000').run();

    expect(byName.isRight(), isTrue);
    expect(byName.toNullable(), isNull);
    expect(byPostalCode.toNullable(), branch);
  });

  test('getCoverage y las tarifas configuradas devuelven la respuesta', () async {
    when(() => datasource.getCoverage('b1'))
        .thenAnswer((_) async => ['64000']);
    when(datasource.getBranchesWithRates).thenAnswer((_) async => {'b1'});

    expect(
      (await repository.getCoverage('b1').run()).toNullable(),
      ['64000'],
    );
    expect(
      (await repository.getBranchesWithConfiguredRates().run()).toNullable(),
      {'b1'},
    );
  });

  test('updateCoverage llama al datasource', () async {
    when(
      () => datasource.updateCoverage(
        branchId: 'b1',
        postalCodes: ['64000'],
      ),
    ).thenAnswer((_) async {});

    final result = await repository
        .updateCoverage(branchId: 'b1', postalCodes: ['64000'])
        .run();

    expect(result, right(unit));
  });

  test('watchAll emite entidades', () async {
    when(datasource.watchAll).thenAnswer((_) => Stream.value([model]));

    final result = await repository.watchAll().first;

    expect(result.toNullable(), [branch]);
  });

  test('devuelve Left si el datasource falla', () async {
    when(datasource.getAll).thenThrow(Exception('sin red'));

    expect((await repository.getAll().run()).isLeft(), isTrue);
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/get_all_branches_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/get_branches_with_configured_shipping_rates_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/get_coverage_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/watch_branches_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockBranchRepository repository;

  setUp(() => repository = MockBranchRepository());

  test('GetAllBranches devuelve las sucursales', () async {
    final branches = [buildBranch()];
    when(repository.getAll).thenReturn(TaskEither.right(branches));

    final result = await GetAllBranchesUseCase(repository).execute().run();

    expect(result.toNullable(), branches);
  });

  test('GetCoverage devuelve los códigos postales', () async {
    when(() => repository.getCoverage('b1'))
        .thenReturn(TaskEither.right(['64000']));

    final result = await GetCoverageUseCase(repository).execute('b1').run();

    expect(result.toNullable(), ['64000']);
  });

  test('GetBranchesWithConfiguredShippingRates devuelve los ids', () async {
    when(repository.getBranchesWithConfiguredRates)
        .thenReturn(TaskEither.right({'b1'}));

    final result =
        await GetBranchesWithConfiguredShippingRatesUseCase(repository)
            .execute()
            .run();

    expect(result.toNullable(), {'b1'});
  });

  test('WatchBranches entrega los cambios del repositorio', () async {
    final branches = [buildBranch()];
    when(repository.watchAll).thenAnswer(
      (_) => Stream<Either<Failure, List<Branch>>>.value(right(branches)),
    );

    final result = await WatchBranchesUseCase(repository).execute().first;

    expect(result.toNullable(), branches);
  });
}
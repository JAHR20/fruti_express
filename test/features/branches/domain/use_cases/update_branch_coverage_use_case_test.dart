import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/update_branch_coverage_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockBranchRepository repository;
  late UpdateBranchCoverageUseCase useCase;

  setUp(() {
    repository = MockBranchRepository();
    useCase = UpdateBranchCoverageUseCase(repository);
  });

  run(UserRole role) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        branchId: 'b1',
        postalCodes: ['64000'],
      )
      .run();

  test('guarda los códigos postales', () async {
    when(
      () => repository.updateCoverage(
        branchId: 'b1',
        postalCodes: ['64000'],
      ),
    ).thenReturn(TaskEither.right(unit));

    expect(await run(UserRole.admin), right(unit));
  });

  test('rechaza a quien no es admin', () async {
    expect((await run(UserRole.manager)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
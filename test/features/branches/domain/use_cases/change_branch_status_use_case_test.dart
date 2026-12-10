import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/change_branch_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockBranchRepository repository;
  late ChangeBranchStatusUseCase useCase;

  setUpAll(() => registerFallbackValue(buildBranch()));

  setUp(() {
    repository = MockBranchRepository();
    useCase = ChangeBranchStatusUseCase(repository);
    when(
      () => repository.getById('b1'),
    ).thenReturn(TaskEither.right(buildBranch()));
  });

  change(bool newState, {UserRole role = UserRole.admin}) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        branchId: 'b1',
        newState: newState,
      )
      .run();

  test('desactiva la sucursal', () async {
    final inactive = buildBranch(active: false);
    when(
      () => repository.update(inactive),
    ).thenReturn(TaskEither.right(inactive));

    expect((await change(false)).toNullable(), inactive);
  });

  test('rechaza si ya está en ese estado', () async {
    expect((await change(true)).isLeft(), isTrue);
    verifyNever(() => repository.update(any()));
  });

  test('falla si la sucursal no existe', () async {
    when(() => repository.getById('b1')).thenReturn(TaskEither.right(null));

    final result = await change(false);

    expect(
      result.getLeft().toNullable(),
      const Failure.notFound(FailureCode.branchNotFound),
    );
  });

  test('rechaza a quien no es admin', () async {
    expect((await change(false, role: UserRole.manager)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}

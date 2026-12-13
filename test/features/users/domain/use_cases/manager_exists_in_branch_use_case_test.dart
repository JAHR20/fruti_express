import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/manager_exists_in_branch_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late ManagerExistsInBranchUseCase useCase;

  setUp(() {
    repository = MockUserRepository();
    useCase = ManagerExistsInBranchUseCase(repository);
  });

  test('el admin consulta si hay encargado', () async {
    when(() => repository.managerExistsInBranch('b1'))
        .thenReturn(TaskEither.right(true));

    final result = await useCase
        .execute(requester: buildAppUser(role: UserRole.admin), branchId: 'b1')
        .run();

    expect(result.toNullable(), isTrue);
  });

  test('los demás roles no pueden consultarlo', () async {
    for (final role in [
      UserRole.manager,
      UserRole.deliveryPerson,
      UserRole.customer,
    ]) {
      final result = await useCase
          .execute(requester: buildAppUser(role: role), branchId: 'b1')
          .run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.noPermissionToPerformAction),
        reason: '$role',
      );
    }
    verifyZeroInteractions(repository);
  });

  test('rechaza una sucursal vacía', () async {
    final result = await useCase
        .execute(requester: buildAppUser(role: UserRole.admin), branchId: ' ')
        .run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.branchMustBeSpecified),
    );
  });
}
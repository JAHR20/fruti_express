import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_all_users_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late GetAllUsersUseCase useCase;

  setUp(() {
    repository = MockUserRepository();
    useCase = GetAllUsersUseCase(repository);
  });

  test('el admin recibe todos los usuarios', () async {
    final users = [buildAppUser()];
    when(repository.getAll).thenReturn(TaskEither.right(users));

    final result =
        await useCase.execute(buildAppUser(role: UserRole.admin)).run();

    expect(result.toNullable(), users);
  });

  test('los demás roles no pueden ver la lista completa', () async {
    for (final role in [
      UserRole.manager,
      UserRole.deliveryPerson,
      UserRole.customer,
    ]) {
      final result = await useCase.execute(buildAppUser(role: role)).run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.accessDeniedAdminOnlyGlobalList),
        reason: '$role',
      );
    }
    verifyZeroInteractions(repository);
  });
}
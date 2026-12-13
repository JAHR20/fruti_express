import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/search_users_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late SearchUsersUseCase useCase;
  final admin = buildAppUser(role: UserRole.admin);

  setUp(() {
    repository = MockUserRepository();
    useCase = SearchUsersUseCase(repository);
  });

  test('el personal busca usuarios', () async {
    final users = [buildAppUser()];
    when(() => repository.searchUsers('ana'))
        .thenReturn(TaskEither.right(users));

    for (final role in [UserRole.admin, UserRole.manager]) {
      final result = await useCase
          .execute(currentUser: buildAppUser(role: role), query: 'ana')
          .run();

      expect(result.toNullable(), users, reason: '$role');
    }
  });

  test('una búsqueda vacía devuelve una lista vacía sin consultar', () async {
    final result = await useCase.execute(currentUser: admin, query: '  ').run();

    expect(result.toNullable(), isEmpty);
    verifyZeroInteractions(repository);
  });

  test('el cliente y el repartidor no pueden buscar', () async {
    for (final role in [UserRole.customer, UserRole.deliveryPerson]) {
      final result = await useCase
          .execute(currentUser: buildAppUser(role: role), query: 'ana')
          .run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.accessDenied),
        reason: '$role',
      );
    }
    verifyZeroInteractions(repository);
  });
}
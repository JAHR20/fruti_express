import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_user_by_id_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late GetUserByIdUseCase useCase;

  setUp(() {
    repository = MockUserRepository();
    useCase = GetUserByIdUseCase(repository);
  });

  test('cualquiera puede ver su propio perfil', () async {
    final me = buildAppUser(id: 'u1');
    when(() => repository.getById('u1')).thenReturn(TaskEither.right(me));

    final result = await useCase.execute(requester: me, targetId: 'u1').run();

    expect(result.toNullable(), me);
  });

  test('el personal puede ver el perfil de otro usuario', () async {
    final other = buildAppUser(id: 'u2');
    when(() => repository.getById('u2')).thenReturn(TaskEither.right(other));

    for (final role in [UserRole.admin, UserRole.manager]) {
      final result = await useCase
          .execute(requester: buildAppUser(role: role), targetId: 'u2')
          .run();

      expect(result.toNullable(), other, reason: '$role');
    }
  });

  test('el cliente y el repartidor no pueden ver a otros', () async {
    for (final role in [UserRole.customer, UserRole.deliveryPerson]) {
      final result = await useCase
          .execute(requester: buildAppUser(role: role), targetId: 'u2')
          .run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.noPermissionToViewOtherProfiles),
        reason: '$role',
      );
    }
    verifyZeroInteractions(repository);
  });

  test('rechaza un id vacío', () async {
    final result = await useCase
        .execute(requester: buildAppUser(role: UserRole.admin), targetId: ' ')
        .run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.emptySearchId),
    );
    verifyZeroInteractions(repository);
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/update_profile_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late UpdateProfileUseCase useCase;
  final profile = buildUserProfile();

  setUp(() {
    repository = MockUserRepository();
    useCase = UpdateProfileUseCase(repository);
    when(() => repository.update(profile))
        .thenReturn(TaskEither.right(profile));
  });

  test('cada usuario edita su propio perfil', () async {
    for (final role in UserRole.values) {
      final result = await useCase
          .execute(
            requester: buildAppUser(id: 'u1', role: role),
            profileToEdit: profile,
          )
          .run();

      expect(result.toNullable(), profile, reason: '$role');
    }
  });

  test('el admin edita el perfil de otro', () async {
    final result = await useCase
        .execute(
          requester: buildAppUser(id: 'a1', role: UserRole.admin),
          profileToEdit: profile,
        )
        .run();

    expect(result.toNullable(), profile);
  });

  test('los demás no pueden editar el perfil de otro', () async {
    for (final role in [
      UserRole.manager,
      UserRole.deliveryPerson,
      UserRole.customer,
    ]) {
      final result = await useCase
          .execute(
            requester: buildAppUser(id: 'x1', role: role),
            profileToEdit: profile,
          )
          .run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.noPermissionToPerformAction),
        reason: '$role',
      );
    }
    verifyNever(() => repository.update(profile));
  });
}
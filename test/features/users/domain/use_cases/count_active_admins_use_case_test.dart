import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/count_active_admins_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late CountActiveAdminsUseCase useCase;

  setUp(() {
    repository = MockUserRepository();
    useCase = CountActiveAdminsUseCase(repository);
  });

  test('el personal recibe el conteo', () async {
    when(repository.countActiveAdmins).thenReturn(TaskEither.right(2));

    for (final role in [UserRole.admin, UserRole.manager]) {
      final result =
          await useCase.execute(buildAppUser(role: role)).run();

      expect(result.toNullable(), 2, reason: '$role');
    }
  });

  test('el cliente y el repartidor no pueden verlo', () async {
    for (final role in [UserRole.customer, UserRole.deliveryPerson]) {
      final result = await useCase.execute(buildAppUser(role: role)).run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.accessDeniedToStaffMetrics),
        reason: '$role',
      );
    }
    verifyZeroInteractions(repository);
  });
}
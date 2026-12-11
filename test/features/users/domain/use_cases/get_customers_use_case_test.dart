import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_customers_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late GetCustomersUseCase useCase;

  setUp(() {
    repository = MockUserRepository();
    useCase = GetCustomersUseCase(repository);
  });

  test('el admin recibe solo los clientes', () async {
    final customer = buildAppUser(id: 'c1');
    when(repository.getAll).thenReturn(
      TaskEither.right([
        customer,
        buildAppUser(id: 'm1', role: UserRole.manager),
        buildAppUser(id: 'a1', role: UserRole.admin),
      ]),
    );

    final result =
        await useCase.execute(buildAppUser(role: UserRole.admin)).run();

    expect(result.toNullable(), [customer]);
  });

  test('el encargado recibe los clientes que compraron en su sucursal', () async {
    final customers = [buildAppUser(id: 'c1')];
    when(() => repository.getCustomersWhoBoughtInBranch('b1'))
        .thenReturn(TaskEither.right(customers));

    final result = await useCase
        .execute(buildAppUser(role: UserRole.manager, branchId: 'b1'))
        .run();

    expect(result.toNullable(), customers);
    verifyNever(repository.getAll);
  });

  test('un encargado sin sucursal recibe un error', () async {
    final result =
        await useCase.execute(buildAppUser(role: UserRole.manager)).run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.managerProfileHasNoBranch),
    );
  });

  test('el repartidor y el cliente no pueden verlos', () async {
    for (final role in [UserRole.deliveryPerson, UserRole.customer]) {
      final result = await useCase.execute(buildAppUser(role: role)).run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.noPermissionToViewCustomers),
        reason: '$role',
      );
    }
    verifyZeroInteractions(repository);
  });
}
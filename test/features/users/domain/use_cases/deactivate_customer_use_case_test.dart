import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/deactivate_customer_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late DeactivateCustomerUseCase useCase;

  final manager = buildAppUser(
    id: 'm1',
    role: UserRole.manager,
    branchId: 'b1',
  );
  final admin = buildAppUser(id: 'a1', role: UserRole.admin);
  final customer = buildAppUser(id: 'c1');
  final courier = buildAppUser(
    id: 'd1',
    role: UserRole.deliveryPerson,
    branchId: 'b1',
  );

  setUp(() {
    repository = MockUserRepository();
    useCase = DeactivateCustomerUseCase(repository);
    when(
      () => repository.deactivateCustomer(id: 'c1', reason: 'Motivo'),
    ).thenReturn(TaskEither.right(unit));
  });

  test('el encargado desactiva a un cliente y se manda el motivo sin espacios',
      () async {
    final result = await useCase
        .execute(currentUser: manager, target: customer, reason: '  Motivo  ')
        .run();

    expect(result.isRight(), isTrue);
    verify(
      () => repository.deactivateCustomer(id: 'c1', reason: 'Motivo'),
    ).called(1);
  });

  test('el admin no usa este caso de uso', () async {
    final result = await useCase
        .execute(currentUser: admin, target: customer, reason: 'Motivo')
        .run();

    expect(
      result.getLeft().toNullable(),
      const Failure.unauthorized(FailureCode.noPermissionToPerformAction),
    );
    verifyZeroInteractions(repository);
  });

  test('el encargado no desactiva a un repartidor con este caso de uso',
      () async {
    final result = await useCase
        .execute(currentUser: manager, target: courier, reason: 'Motivo')
        .run();

    expect(
      result.getLeft().toNullable(),
      const Failure.unauthorized(FailureCode.noPermissionToPerformAction),
    );
    verifyZeroInteractions(repository);
  });

  test('rechaza un motivo vacío o de solo espacios', () async {
    final result = await useCase
        .execute(currentUser: manager, target: customer, reason: '   ')
        .run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.deactivationReasonRequired),
    );
    verifyZeroInteractions(repository);
  });

  test('rechaza a un cliente que ya está desactivado', () async {
    final result = await useCase
        .execute(
          currentUser: manager,
          target: customer.copyWith(active: false),
          reason: 'Motivo',
        )
        .run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.userAlreadyDeactivated),
    );
    verifyZeroInteractions(repository);
  });

  test('devuelve el error del servidor tal cual', () async {
    const failure = Failure.validation(FailureCode.customerHasNoOrdersInBranch);
    when(
      () => repository.deactivateCustomer(id: 'c1', reason: 'Motivo'),
    ).thenReturn(TaskEither.left(failure));

    final result = await useCase
        .execute(currentUser: manager, target: customer, reason: 'Motivo')
        .run();

    expect(result.getLeft().toNullable(), failure);
  });
}
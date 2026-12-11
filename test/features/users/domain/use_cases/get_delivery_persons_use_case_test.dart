import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_delivery_persons_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late GetDeliveryPersonsUseCase useCase;
  final couriers = [buildAppUser(id: 'd1', role: UserRole.deliveryPerson)];

  setUp(() {
    repository = MockUserRepository();
    useCase = GetDeliveryPersonsUseCase(repository);
  });

  test('el admin puede pedir todos o los de una sucursal', () async {
    when(() => repository.getDeliveryPersons(branchId: null))
        .thenReturn(TaskEither.right(couriers));
    when(() => repository.getDeliveryPersons(branchId: 'b2'))
        .thenReturn(TaskEither.right([]));
    final admin = buildAppUser(role: UserRole.admin);

    final all = await useCase(requester: admin).run();
    final ofBranch =
        await useCase(requester: admin, optionalBranchId: 'b2').run();

    expect(all.toNullable(), couriers);
    expect(ofBranch.toNullable(), isEmpty);
  });

  test('el encargado solo ve los de su sucursal aunque pida otra', () async {
    when(() => repository.getDeliveryPersons(branchId: 'b1'))
        .thenReturn(TaskEither.right(couriers));

    final result = await useCase(
      requester: buildAppUser(role: UserRole.manager, branchId: 'b1'),
      optionalBranchId: 'b2',
    ).run();

    expect(result.toNullable(), couriers);
    verifyNever(() => repository.getDeliveryPersons(branchId: 'b2'));
  });

  test('un encargado sin sucursal recibe un error', () async {
    final result =
        await useCase(requester: buildAppUser(role: UserRole.manager)).run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.managerProfileHasNoBranch),
    );
  });

  test('el repartidor y el cliente no pueden verlos', () async {
    for (final role in [UserRole.deliveryPerson, UserRole.customer]) {
      final result = await useCase(requester: buildAppUser(role: role)).run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.noPermissionToViewDeliveryPersons),
        reason: '$role',
      );
    }
    verifyZeroInteractions(repository);
  });
}
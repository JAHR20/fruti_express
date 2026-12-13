import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/change_user_role_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late ChangeUserRoleUseCase useCase;
  final admin = buildAppUser(id: 'a1', role: UserRole.admin);
  final customer = buildAppUser(id: 'c1');

  setUpAll(() => registerFallbackValue(UserRole.customer));

  setUp(() {
    repository = MockUserRepository();
    useCase = ChangeUserRoleUseCase(repository);
  });

  void stubTarget(AppUser target) => when(() => repository.getById(target.id))
      .thenReturn(TaskEither.right(target));

  void stubChange(AppUser target, UserRole role, String? branchId) => when(
    () => repository.changeRole(
      id: target.id,
      newRole: role,
      branchId: branchId,
    ),
  ).thenReturn(
    TaskEither.right(target.copyWith(role: role, branchId: branchId)),
  );

  Future<Either<Failure, AppUser>> change(
    AppUser target,
    UserRole role, {
    String? branch,
    AppUser? by,
  }) => useCase
      .execute(
        currentUser: by ?? admin,
        targetUserId: target.id,
        newRole: role,
        assignedBranchId: branch,
      )
      .run();

  void expectNoChange() => verifyNever(
    () => repository.changeRole(
      id: any(named: 'id'),
      newRole: any(named: 'newRole'),
      branchId: any(named: 'branchId'),
    ),
  );

  test('solo el admin puede cambiar roles', () async {
    for (final role in [
      UserRole.manager,
      UserRole.deliveryPerson,
      UserRole.customer,
    ]) {
      final result = await change(
        customer,
        UserRole.deliveryPerson,
        branch: 'b1',
        by: buildAppUser(id: 'x1', role: role, branchId: 'b1'),
      );

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.onlyAdminCanAssignRole),
        reason: '$role',
      );
    }
    verifyZeroInteractions(repository);
  });

  test('convierte a un cliente en repartidor de una sucursal', () async {
    stubTarget(customer);
    stubChange(customer, UserRole.deliveryPerson, 'b1');

    final result =
        (await change(customer, UserRole.deliveryPerson, branch: 'b1'))
            .toNullable()!;

    expect(result.role, UserRole.deliveryPerson);
    expect(result.branchId, 'b1');
  });

  test('un repartidor necesita sucursal', () async {
    stubTarget(customer);

    final result = await change(customer, UserRole.deliveryPerson);

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.branchMissingForDeliveryPerson),
    );
    expectNoChange();
  });

  test('un encargado necesita sucursal', () async {
    stubTarget(customer);

    final result = await change(customer, UserRole.manager);

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.branchMustBeSpecified),
    );
    expectNoChange();
  });

  test('nombra encargado si la sucursal no tiene uno', () async {
    stubTarget(customer);
    when(() => repository.managerExistsInBranch('b1'))
        .thenReturn(TaskEither.right(false));
    stubChange(customer, UserRole.manager, 'b1');

    final result =
        (await change(customer, UserRole.manager, branch: 'b1')).toNullable()!;

    expect(result.role, UserRole.manager);
    expect(result.branchId, 'b1');
  });

  test('rechaza si la sucursal ya tiene encargado', () async {
    stubTarget(customer);
    when(() => repository.managerExistsInBranch('b1'))
        .thenReturn(TaskEither.right(true));

    final result = await change(customer, UserRole.manager, branch: 'b1');

    expect(
      result.getLeft().toNullable(),
      const Failure.alreadyExists(FailureCode.branchAlreadyHasManager),
    );
    expectNoChange();
  });

  test('un administrador o un cliente quedan sin sucursal', () async {
    final manager = buildAppUser(
      id: 'm1',
      role: UserRole.manager,
      branchId: 'b1',
    );
    stubTarget(manager);
    stubChange(manager, UserRole.admin, null);

    final result = (await change(manager, UserRole.admin)).toNullable()!;

    expect(result.role, UserRole.admin);
    expect(result.branchId, isNull);
  });

  group('último administrador', () {
    final otherAdmin = buildAppUser(id: 'a2', role: UserRole.admin);

    test('no se puede quitar el rol al único administrador activo', () async {
      stubTarget(otherAdmin);
      when(repository.countActiveAdmins).thenReturn(TaskEither.right(1));

      final result = await change(otherAdmin, UserRole.customer);

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.mustHaveOneActiveAdmin),
      );
      expectNoChange();
    });

    test('sí se puede si quedan otros administradores activos', () async {
      stubTarget(otherAdmin);
      when(repository.countActiveAdmins).thenReturn(TaskEither.right(2));
      stubChange(otherAdmin, UserRole.customer, null);

      expect((await change(otherAdmin, UserRole.customer)).isRight(), isTrue);
    });

    test('un administrador desactivado se puede cambiar sin contar', () async {
      final inactive = buildAppUser(
        id: 'a3',
        role: UserRole.admin,
        active: false,
      );
      stubTarget(inactive);
      stubChange(inactive, UserRole.customer, null);

      expect((await change(inactive, UserRole.customer)).isRight(), isTrue);
      verifyNever(repository.countActiveAdmins);
    });

    test('mantener el rol de administrador no cuenta', () async {
      stubTarget(otherAdmin);
      stubChange(otherAdmin, UserRole.admin, null);

      expect((await change(otherAdmin, UserRole.admin)).isRight(), isTrue);
      verifyNever(repository.countActiveAdmins);
    });
  });
}
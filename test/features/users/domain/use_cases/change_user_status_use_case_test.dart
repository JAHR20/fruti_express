import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/change_user_status_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late ChangeUserStatusUseCase useCase;
  final admin = buildAppUser(id: 'a1', role: UserRole.admin);

  setUp(() {
    repository = MockUserRepository();
    useCase = ChangeUserStatusUseCase(repository);
  });

  void stubTarget(AppUser target) => when(() => repository.getById(target.id))
      .thenReturn(TaskEither.right(target));

  void stubChange(AppUser target, bool active) => when(
    () => repository.changeStatus(id: target.id, active: active),
  ).thenReturn(TaskEither.right(target.copyWith(active: active)));

  Future<Either<Failure, AppUser>> change(
    AppUser target, {
    required bool activate,
    AppUser? by,
  }) => useCase
      .execute(
        currentUser: by ?? admin,
        targetUserId: target.id,
        activate: activate,
      )
      .run();

  void expectNoChange() => verifyNever(
    () => repository.changeStatus(
      id: any(named: 'id'),
      active: any(named: 'active'),
    ),
  );

  group('permisos', () {
    test('el admin desactiva y reactiva a cualquier usuario', () async {
      final customer = buildAppUser(id: 'c1');
      stubTarget(customer);
      stubChange(customer, false);

      final result = await change(customer, activate: false);

      expect(result.toNullable()!.active, isFalse);
    });

    test('el admin reactiva a un usuario desactivado', () async {
      final inactive = buildAppUser(id: 'c1', active: false);
      stubTarget(inactive);
      stubChange(inactive, true);

      final result = await change(inactive, activate: true);

      expect(result.toNullable()!.active, isTrue);
    });

    test('el encargado desactiva a un repartidor de su sucursal', () async {
      final courier = buildAppUser(
        id: 'd1',
        role: UserRole.deliveryPerson,
        branchId: 'b1',
      );
      stubTarget(courier);
      stubChange(courier, false);
      final manager = buildAppUser(
        id: 'm1',
        role: UserRole.manager,
        branchId: 'b1',
      );

      final result = await change(courier, activate: false, by: manager);

      expect(result.isRight(), isTrue);
    });

    test('el encargado no puede con repartidores de otra sucursal', () async {
      final courier = buildAppUser(
        id: 'd1',
        role: UserRole.deliveryPerson,
        branchId: 'b2',
      );
      stubTarget(courier);
      final manager = buildAppUser(
        id: 'm1',
        role: UserRole.manager,
        branchId: 'b1',
      );

      final result = await change(courier, activate: false, by: manager);

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.noPermissionToPerformAction),
      );
      expectNoChange();
    });

    test('el encargado no puede con clientes ni administradores', () async {
      final manager = buildAppUser(
        id: 'm1',
        role: UserRole.manager,
        branchId: 'b1',
      );

      for (final role in [UserRole.customer, UserRole.admin]) {
        final target = buildAppUser(id: 't-$role', role: role, branchId: 'b1');
        stubTarget(target);

        final result = await change(target, activate: false, by: manager);

        expect(result.isLeft(), isTrue, reason: '$role');
      }
      expectNoChange();
    });

    test('el cliente y el repartidor no pueden cambiar estados', () async {
      final target = buildAppUser(id: 'c2');
      stubTarget(target);

      for (final role in [UserRole.customer, UserRole.deliveryPerson]) {
        final result = await change(
          target,
          activate: false,
          by: buildAppUser(id: 'x1', role: role, branchId: 'b1'),
        );

        expect(result.isLeft(), isTrue, reason: '$role');
      }
      expectNoChange();
    });
  });

  group('cuenta propia', () {
    test('nadie cambia su propio estado, ni siquiera el admin', () async {
      for (final activate in [true, false]) {
        final result = await change(admin, activate: activate);

        expect(
          result.getLeft().toNullable(),
          const Failure.validation(FailureCode.cannotChangeOwnStatus),
        );
      }
      verifyZeroInteractions(repository);
    });
  });

  group('estado actual', () {
    test('rechaza activar a quien ya está activo', () async {
      final customer = buildAppUser(id: 'c1');
      stubTarget(customer);

      final result = await change(customer, activate: true);

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.userAlreadyActive),
      );
      expectNoChange();
    });

    test('rechaza desactivar a quien ya está desactivado', () async {
      final inactive = buildAppUser(id: 'c1', active: false);
      stubTarget(inactive);

      final result = await change(inactive, activate: false);

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.userAlreadyDeactivated),
      );
      expectNoChange();
    });
  });

  group('último administrador', () {
    final otherAdmin = buildAppUser(id: 'a2', role: UserRole.admin);

    test('no se desactiva al único administrador activo', () async {
      stubTarget(otherAdmin);
      when(repository.countActiveAdmins).thenReturn(TaskEither.right(1));

      final result = await change(otherAdmin, activate: false);

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.mustHaveOneActiveAdmin),
      );
      expectNoChange();
    });

    test('sí se desactiva si quedan otros administradores activos', () async {
      stubTarget(otherAdmin);
      when(repository.countActiveAdmins).thenReturn(TaskEither.right(2));
      stubChange(otherAdmin, false);

      expect((await change(otherAdmin, activate: false)).isRight(), isTrue);
    });

    test('reactivar a un administrador no revisa el conteo', () async {
      final inactiveAdmin = buildAppUser(
        id: 'a3',
        role: UserRole.admin,
        active: false,
      );
      stubTarget(inactiveAdmin);
      stubChange(inactiveAdmin, true);

      expect((await change(inactiveAdmin, activate: true)).isRight(), isTrue);
      verifyNever(repository.countActiveAdmins);
    });

    test('desactivar a un no administrador no cuenta administradores', () async {
      final customer = buildAppUser(id: 'c1');
      stubTarget(customer);
      stubChange(customer, false);

      await change(customer, activate: false);

      verifyNever(repository.countActiveAdmins);
    });
  });
}
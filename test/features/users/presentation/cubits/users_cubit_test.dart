import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/change_user_role_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/change_user_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/count_active_admins_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/deactivate_customer_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_all_users_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_customers_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_delivery_persons_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_user_by_id_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/manager_exists_in_branch_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/search_users_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/users_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/users_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late UsersCubit cubit;
  final admin = buildAppUser(id: 'a1', role: UserRole.admin);
  final manager = buildAppUser(
    id: 'm1',
    role: UserRole.manager,
    branchId: 'b1',
  );
  final customer = buildAppUser(id: 'c1');
  final courier = buildAppUser(
    id: 'd1',
    role: UserRole.deliveryPerson,
    branchId: 'b1',
  );

  setUpAll(() => registerFallbackValue(UserRole.customer));

  setUp(() {
    repository = MockUserRepository();
    cubit = UsersCubit(
      searchUsersUseCase: SearchUsersUseCase(repository),
      changeUserStatusUseCase: ChangeUserStatusUseCase(repository),
      changeUserRoleUseCase: ChangeUserRoleUseCase(repository),
      countActiveAdminsUseCase: CountActiveAdminsUseCase(repository),
      managerExistsInBranchUseCase: ManagerExistsInBranchUseCase(repository),
      getCustomersUseCase: GetCustomersUseCase(repository),
      getDeliveryPersonsUseCase: GetDeliveryPersonsUseCase(repository),
      getUserByIdUseCase: GetUserByIdUseCase(repository),
      getAllUsersUseCase: GetAllUsersUseCase(repository),
      deactivateCustomerUseCase: DeactivateCustomerUseCase(repository),
    );
    when(repository.getAll).thenReturn(TaskEither.right([customer]));
    when(() => repository.getById('c1')).thenReturn(TaskEither.right(customer));
    when(() => repository.getById('d1')).thenReturn(TaskEither.right(courier));
    when(
      () => repository.changeStatus(id: 'c1', active: false),
    ).thenReturn(TaskEither.right(customer.copyWith(active: false)));
    when(
      () => repository.changeStatus(id: 'd1', active: false),
    ).thenReturn(TaskEither.right(courier.copyWith(active: false)));
    when(
      () => repository.getDeliveryPersons(branchId: 'b1'),
    ).thenReturn(TaskEither.right([courier]));
    when(
      () => repository.getCustomersWhoBoughtInBranch('b1'),
    ).thenReturn(TaskEither.right([customer]));
    when(
      () =>
          repository.deactivateCustomer(id: 'c1', reason: 'Cancela sin avisar'),
    ).thenReturn(TaskEither.right(unit));
  });

  tearDown(() => cubit.close());

  group('cargas', () {
    test('el admin carga todos los usuarios', () async {
      await cubit.loadUsers(admin);

      expect(cubit.state.users, [customer]);
      expect(cubit.state.tab, UsersTab.all);
      expect(cubit.state.isLoading, isFalse);
    });

    test('un encargado no puede cargar la lista completa', () async {
      await cubit.loadUsers(manager);

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.isLoading, isFalse);
    });

    test('carga los clientes y cambia de pestaña', () async {
      await cubit.loadCustomers(manager);

      expect(cubit.state.users, [customer]);
      expect(cubit.state.tab, UsersTab.customers);
    });

    test('el encargado solo ve los repartidores de su sucursal', () async {
      await cubit.loadDeliveryPersons(currentUser: manager);

      expect(cubit.state.users, [courier]);
      expect(cubit.state.tab, UsersTab.deliveryPersons);
    });

    test('una respuesta atrasada no pisa la pestaña nueva', () async {
      final slow = Completer<Either<Failure, List<AppUser>>>();
      when(repository.getAll).thenReturn(TaskEither(() => slow.future));

      final first = cubit.loadUsers(admin);
      await cubit.loadCustomers(manager);
      slow.complete(right([buildAppUser(id: 'x1')]));
      await first;

      expect(cubit.state.users, [customer]);
      expect(cubit.state.tab, UsersTab.customers);
    });

    test(
      'al cambiar de pestaña quita la lista anterior mientras carga',
      () async {
        final slow = Completer<Either<Failure, List<AppUser>>>();
        await cubit.loadDeliveryPersons(currentUser: manager);
        when(
          () => repository.getCustomersWhoBoughtInBranch('b1'),
        ).thenReturn(TaskEither(() => slow.future));

        final loading = cubit.loadCustomers(manager);

        expect(cubit.state.users, isEmpty);
        expect(cubit.state.tab, UsersTab.customers);
        expect(cubit.state.isLoading, isTrue);

        slow.complete(right([customer]));
        await loading;

        expect(cubit.state.users, [customer]);
        expect(cubit.state.isLoading, isFalse);
      },
    );

    test(
      'al recargar la misma pestaña conserva la lista mientras carga',
      () async {
        final slow = Completer<Either<Failure, List<AppUser>>>();
        await cubit.loadCustomers(manager);
        when(
          () => repository.getCustomersWhoBoughtInBranch('b1'),
        ).thenReturn(TaskEither(() => slow.future));

        final reloading = cubit.loadCustomers(manager);

        expect(cubit.state.users, [customer]);
        expect(cubit.state.isLoading, isTrue);

        slow.complete(right([customer]));
        await reloading;

        expect(cubit.state.isLoading, isFalse);
      },
    );
  });

  group('búsqueda', () {
    test('muestra los resultados', () async {
      when(
        () => repository.searchUsers('ana'),
      ).thenReturn(TaskEither.right([customer]));

      await cubit.searchUsers(currentUser: admin, query: ' ana ');

      expect(cubit.state.users, [customer]);
      expect(cubit.state.searchQuery, 'ana');
    });

    test('una búsqueda vacía recarga la pestaña actual', () async {
      await cubit.loadCustomers(manager);

      await cubit.searchUsers(currentUser: manager, query: '  ');

      expect(cubit.state.searchQuery, '');
      expect(cubit.state.tab, UsersTab.customers);
      verify(() => repository.getCustomersWhoBoughtInBranch('b1')).called(2);
    });
  });

  group('cambiar estado', () {
    test('recarga la pestaña actual y no la lista completa', () async {
      await cubit.loadDeliveryPersons(currentUser: manager);

      await cubit.changeUserStatus(
        currentUser: manager,
        targetUserId: 'd1',
        activate: false,
      );

      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.processingUserId, isNull);
      expect(cubit.state.tab, UsersTab.deliveryPersons);
      verify(() => repository.getDeliveryPersons(branchId: 'b1')).called(2);
      verifyNever(repository.getAll);
    });

    test('conserva la búsqueda activa al recargar', () async {
      when(
        () => repository.searchUsers('ana'),
      ).thenReturn(TaskEither.right([customer]));
      await cubit.searchUsers(currentUser: admin, query: 'ana');

      await cubit.changeUserStatus(
        currentUser: admin,
        targetUserId: 'c1',
        activate: false,
      );

      verify(() => repository.searchUsers('ana')).called(2);
      expect(cubit.state.searchQuery, 'ana');
    });

    test('muestra el error si no se puede', () async {
      await cubit.changeUserStatus(
        currentUser: admin,
        targetUserId: 'a1',
        activate: false,
      );

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.processingUserId, isNull);
      expect(cubit.state.isLoading, isFalse);
    });

    test('un doble toque cambia el estado una sola vez', () async {
      final response = Completer<Either<Failure, AppUser>>();
      when(
        () => repository.changeStatus(id: 'c1', active: false),
      ).thenReturn(TaskEither(() => response.future));

      final firstTap = cubit.changeUserStatus(
        currentUser: admin,
        targetUserId: 'c1',
        activate: false,
      );
      final secondTap = cubit.changeUserStatus(
        currentUser: admin,
        targetUserId: 'c1',
        activate: false,
      );
      response.complete(right(customer.copyWith(active: false)));
      await Future.wait([firstTap, secondTap]);

      verify(() => repository.changeStatus(id: 'c1', active: false)).called(1);
    });
  });

  group('desactivar cliente', () {
    test('el encargado desactiva y recarga la pestaña de clientes', () async {
      await cubit.loadCustomers(manager);

      await cubit.deactivateCustomer(
        currentUser: manager,
        target: customer,
        reason: 'Cancela sin avisar',
      );

      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.processingUserId, isNull);
      expect(cubit.state.tab, UsersTab.customers);
      verify(
        () => repository.deactivateCustomer(
          id: 'c1',
          reason: 'Cancela sin avisar',
        ),
      ).called(1);
      verify(() => repository.getCustomersWhoBoughtInBranch('b1')).called(2);
    });

    test('muestra el error del servidor y no recarga', () async {
      when(
        () => repository.deactivateCustomer(
          id: 'c1',
          reason: 'Cancela sin avisar',
        ),
      ).thenReturn(
        TaskEither.left(
          const Failure.validation(FailureCode.customerHasNoOrdersInBranch),
        ),
      );
      await cubit.loadCustomers(manager);

      await cubit.deactivateCustomer(
        currentUser: manager,
        target: customer,
        reason: 'Cancela sin avisar',
      );

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.processingUserId, isNull);
      expect(cubit.state.isLoading, isFalse);
      verify(() => repository.getCustomersWhoBoughtInBranch('b1')).called(1);
    });

    test('quien no es encargado no puede desactivar clientes', () async {
      await cubit.deactivateCustomer(
        currentUser: admin,
        target: customer,
        reason: 'Cancela sin avisar',
      );

      expect(cubit.state.errorMessage, isNotNull);
      verifyNever(
        () => repository.deactivateCustomer(
          id: any(named: 'id'),
          reason: any(named: 'reason'),
        ),
      );
    });

    test('un doble toque desactiva una sola vez', () async {
      final response = Completer<Either<Failure, Unit>>();
      when(
        () => repository.deactivateCustomer(
          id: 'c1',
          reason: 'Cancela sin avisar',
        ),
      ).thenReturn(TaskEither(() => response.future));

      final firstTap = cubit.deactivateCustomer(
        currentUser: manager,
        target: customer,
        reason: 'Cancela sin avisar',
      );
      final secondTap = cubit.deactivateCustomer(
        currentUser: manager,
        target: customer,
        reason: 'Cancela sin avisar',
      );
      response.complete(right(unit));
      await Future.wait([firstTap, secondTap]);

      verify(
        () => repository.deactivateCustomer(
          id: 'c1',
          reason: 'Cancela sin avisar',
        ),
      ).called(1);
    });
  });

  group('cambiar rol', () {
    test('el admin cambia el rol y recarga', () async {
      when(
        () => repository.changeRole(
          id: 'c1',
          newRole: UserRole.deliveryPerson,
          branchId: 'b1',
        ),
      ).thenReturn(
        TaskEither.right(
          customer.copyWith(role: UserRole.deliveryPerson, branchId: 'b1'),
        ),
      );
      await cubit.loadUsers(admin);

      await cubit.changeRole(
        currentUser: admin,
        targetUserId: 'c1',
        newRole: UserRole.deliveryPerson,
        assignedBranchId: 'b1',
      );

      expect(cubit.state.errorMessage, isNull);
      expect(cubit.state.processingUserId, isNull);
      verify(repository.getAll).called(2);
    });

    test('un encargado no puede cambiar roles', () async {
      await cubit.changeRole(
        currentUser: manager,
        targetUserId: 'c1',
        newRole: UserRole.deliveryPerson,
        assignedBranchId: 'b1',
      );

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.processingUserId, isNull);
      verifyNever(
        () => repository.changeRole(
          id: any(named: 'id'),
          newRole: any(named: 'newRole'),
          branchId: any(named: 'branchId'),
        ),
      );
    });
  });

  group('otras consultas', () {
    test('avisa si la sucursal ya tiene encargado', () async {
      when(
        () => repository.managerExistsInBranch('b1'),
      ).thenReturn(TaskEither.right(true));

      await cubit.verifyBranchManager(currentUser: admin, branchId: 'b1');

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.isLoading, isFalse);
    });

    test('sin encargado no hay error', () async {
      when(
        () => repository.managerExistsInBranch('b1'),
      ).thenReturn(TaskEither.right(false));

      await cubit.verifyBranchManager(currentUser: admin, branchId: 'b1');

      expect(cubit.state.errorMessage, isNull);
    });

    test('un encargado no puede verificar encargados', () async {
      await cubit.verifyBranchManager(currentUser: manager, branchId: 'b1');

      expect(cubit.state.errorMessage, isNotNull);
    });

    test('carga un usuario por id', () async {
      await cubit.loadUserById(currentUser: admin, targetId: 'c1');

      expect(cubit.state.users, [customer]);
    });

    test('checkIfLastAdmin responde según el conteo', () async {
      when(repository.countActiveAdmins).thenReturn(TaskEither.right(1));
      expect(await cubit.checkIfLastAdmin(currentUser: admin), isTrue);

      when(repository.countActiveAdmins).thenReturn(TaskEither.right(2));
      expect(await cubit.checkIfLastAdmin(currentUser: admin), isFalse);
    });

    test('checkIfLastAdmin muestra el error si no hay permiso', () async {
      final result = await cubit.checkIfLastAdmin(
        currentUser: buildAppUser(role: UserRole.customer),
      );

      expect(result, isFalse);
      expect(cubit.state.errorMessage, isNotNull);
    });
  });
}

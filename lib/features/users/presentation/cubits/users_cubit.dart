import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/utils/failure_translator.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/deactivate_customer_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/search_users_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/change_user_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/change_user_role_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/count_active_admins_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/manager_exists_in_branch_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_customers_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_delivery_persons_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_user_by_id_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/get_all_users_use_case.dart';

import 'users_state.dart';

class UsersCubit extends Cubit<UsersState> {
  final SearchUsersUseCase _searchUsersUseCase;
  final ChangeUserStatusUseCase _changeUserStatusUseCase;
  final ChangeUserRoleUseCase _changeUserRoleUseCase;
  final CountActiveAdminsUseCase _countActiveAdminsUseCase;
  final ManagerExistsInBranchUseCase _managerExistsInBranchUseCase;
  final GetCustomersUseCase _getCustomersUseCase;
  final GetDeliveryPersonsUseCase _getDeliveryPersonsUseCase;
  final GetUserByIdUseCase _getUserByIdUseCase;
  final DeactivateCustomerUseCase _deactivateCustomerUseCase;
  final GetAllUsersUseCase _getAllUsersUseCase;

  UsersCubit({
    required SearchUsersUseCase searchUsersUseCase,
    required ChangeUserStatusUseCase changeUserStatusUseCase,
    required ChangeUserRoleUseCase changeUserRoleUseCase,
    required CountActiveAdminsUseCase countActiveAdminsUseCase,
    required ManagerExistsInBranchUseCase managerExistsInBranchUseCase,
    required GetCustomersUseCase getCustomersUseCase,
    required GetDeliveryPersonsUseCase getDeliveryPersonsUseCase,
    required GetUserByIdUseCase getUserByIdUseCase,
    required GetAllUsersUseCase getAllUsersUseCase,
    required DeactivateCustomerUseCase deactivateCustomerUseCase,
  }) : _getAllUsersUseCase = getAllUsersUseCase,
       _deactivateCustomerUseCase = deactivateCustomerUseCase,
       _getUserByIdUseCase = getUserByIdUseCase,
       _getDeliveryPersonsUseCase = getDeliveryPersonsUseCase,
       _getCustomersUseCase = getCustomersUseCase,
       _managerExistsInBranchUseCase = managerExistsInBranchUseCase,
       _changeUserRoleUseCase = changeUserRoleUseCase,
       _changeUserStatusUseCase = changeUserStatusUseCase,
       _countActiveAdminsUseCase = countActiveAdminsUseCase,
       _searchUsersUseCase = searchUsersUseCase,
       super(const UsersState());

  int _requestId = 0;
  String? _deliveryBranchFilter;

  /// Al cambiar de pestaña se vacía la lista para no mostrar la de otra
  /// mientras carga; al recargar la misma pestaña se conserva.
  List<AppUser> _usersFor(UsersTab tab) =>
      state.tab == tab ? state.users : const [];

  Future<void> loadUsers(AppUser currentUser) async {
    final requestId = ++_requestId;
    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        tab: UsersTab.all,
        users: _usersFor(UsersTab.all),
      ),
    );
    final result = await _getAllUsersUseCase.execute(currentUser).run();
    if (isClosed || requestId != _requestId) return;
    result.fold(
      (failure) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: translateFailure(failure),
          ),
        );
      },
      (list) => emit(
        state.copyWith(
          users: list,
          isLoading: false,
          errorMessage: null,
          tab: UsersTab.all,
        ),
      ),
    );
  }

  Future<void> loadCustomers(AppUser currentUser) async {
    final requestId = ++_requestId;
    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        tab: UsersTab.customers,
        users: _usersFor(UsersTab.customers),
      ),
    );
    final result = await _getCustomersUseCase.execute(currentUser).run();
    if (isClosed || requestId != _requestId) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          errorMessage: translateFailure(failure),
        ),
      ),
      (list) => emit(
        state.copyWith(
          users: list,
          isLoading: false,
          errorMessage: null,
          tab: UsersTab.customers,
        ),
      ),
    );
  }

  Future<void> loadDeliveryPersons({
    required AppUser currentUser,
    String? branchIdFilter,
  }) async {
    final requestId = ++_requestId;
    _deliveryBranchFilter = branchIdFilter;
    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        tab: UsersTab.deliveryPersons,
        users: _usersFor(UsersTab.deliveryPersons),
      ),
    );
    final result = await _getDeliveryPersonsUseCase(
      requester: currentUser,
      optionalBranchId: branchIdFilter,
    ).run();
    if (isClosed || requestId != _requestId) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          errorMessage: translateFailure(failure),
        ),
      ),
      (list) => emit(
        state.copyWith(
          users: list,
          isLoading: false,
          errorMessage: null,
          tab: UsersTab.deliveryPersons,
        ),
      ),
    );
  }

  Future<void> searchUsers({
    required AppUser currentUser,
    required String query,
  }) async {
    final cleanQuery = query.trim();

    if (cleanQuery.isEmpty) {
      emit(state.copyWith(searchQuery: ''));
      switch (state.tab) {
        case UsersTab.all:
          return loadUsers(currentUser);
        case UsersTab.deliveryPersons:
          return loadDeliveryPersons(
            currentUser: currentUser,
            branchIdFilter: _deliveryBranchFilter,
          );
        case UsersTab.customers:
          return loadCustomers(currentUser);
      }
    }

    final requestId = ++_requestId;
    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        searchQuery: cleanQuery,
      ),
    );
    final result = await _searchUsersUseCase
        .execute(currentUser: currentUser, query: cleanQuery)
        .run();
    if (isClosed || requestId != _requestId) return;
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          errorMessage: translateFailure(failure),
        ),
      ),
      (list) => emit(
        state.copyWith(
          users: list,
          isLoading: false,
          errorMessage: null,
          searchQuery: cleanQuery,
        ),
      ),
    );
  }

  /// Recarga lo que el usuario está viendo: la búsqueda activa o su pestaña.
  Future<void> _reload(AppUser currentUser) {
    if (state.searchQuery.isNotEmpty) {
      return searchUsers(currentUser: currentUser, query: state.searchQuery);
    }
    switch (state.tab) {
      case UsersTab.all:
        return loadUsers(currentUser);
      case UsersTab.deliveryPersons:
        return loadDeliveryPersons(
          currentUser: currentUser,
          branchIdFilter: _deliveryBranchFilter,
        );
      case UsersTab.customers:
        return loadCustomers(currentUser);
    }
  }

  Future<void> changeUserStatus({
    required AppUser currentUser,
    required String targetUserId,
    required bool activate,
  }) async {
    if (state.processingUserId != null) return;

    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        processingUserId: targetUserId,
      ),
    );
    final result = await _changeUserStatusUseCase
        .execute(
          currentUser: currentUser,
          targetUserId: targetUserId,
          activate: activate,
        )
        .run();

    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: translateFailure(failure),
          processingUserId: null,
        ),
      );
      return;
    }

    emit(state.copyWith(processingUserId: null));
    await _reload(currentUser);
  }

  Future<void> deactivateCustomer({
    required AppUser currentUser,
    required AppUser target,
    required String reason,
  }) async {
    if (state.processingUserId != null) return;

    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        processingUserId: target.id,
      ),
    );
    final result = await _deactivateCustomerUseCase
        .execute(currentUser: currentUser, target: target, reason: reason)
        .run();

    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: translateFailure(failure),
          processingUserId: null,
        ),
      );
      return;
    }

    emit(state.copyWith(processingUserId: null));
    await _reload(currentUser);
  }

  Future<void> changeRole({
    required AppUser currentUser,
    required String targetUserId,
    required UserRole newRole,
    String? assignedBranchId,
  }) async {
    if (state.processingUserId != null) return;

    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        processingUserId: targetUserId,
      ),
    );
    final result = await _changeUserRoleUseCase
        .execute(
          currentUser: currentUser,
          targetUserId: targetUserId,
          newRole: newRole,
          assignedBranchId: assignedBranchId,
        )
        .run();

    final failure = result.getLeft().toNullable();
    if (failure != null) {
      emit(
        state.copyWith(
          isLoading: false,
          errorMessage: translateFailure(failure),
          processingUserId: null,
        ),
      );
      return;
    }

    emit(state.copyWith(processingUserId: null));
    await _reload(currentUser);
  }

  Future<void> verifyBranchManager({
    required AppUser currentUser,
    required String branchId,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _managerExistsInBranchUseCase
        .execute(requester: currentUser, branchId: branchId)
        .run();

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          errorMessage: translateFailure(failure),
        ),
      ),
      (hasManager) {
        if (hasManager) {
          // Generamos el error directamente usando nuestro traductor para mantener el estándar
          final errorMsg = translateFailure(
            const Failure.alreadyExists(FailureCode.branchAlreadyHasManager),
          );
          emit(state.copyWith(isLoading: false, errorMessage: errorMsg));
        } else {
          emit(state.copyWith(isLoading: false, errorMessage: null));
        }
      },
    );
  }

  Future<void> loadUserById({
    required AppUser currentUser,
    required String targetId,
  }) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));
    final result = await _getUserByIdUseCase
        .execute(requester: currentUser, targetId: targetId)
        .run();
    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          errorMessage: translateFailure(failure),
        ),
      ),
      (profile) => emit(
        state.copyWith(users: [profile], isLoading: false, errorMessage: null),
      ),
    );
  }

  Future<bool> checkIfLastAdmin({required AppUser currentUser}) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    final result = await _countActiveAdminsUseCase.execute(currentUser).run();

    return result.fold(
      (failure) {
        emit(
          state.copyWith(
            isLoading: false,
            errorMessage: translateFailure(failure),
          ),
        );
        return false;
      },
      (adminCount) {
        emit(state.copyWith(isLoading: false));
        return adminCount <= 1;
      },
    );
  }
}

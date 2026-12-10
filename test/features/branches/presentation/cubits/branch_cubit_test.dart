import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/change_branch_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/get_all_branches_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/get_branches_with_configured_shipping_rates_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/watch_branches_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/get_branches_with_configured_shipping_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockBranchRepository branches;
  late MockShippingRepository shipping;
  late StreamController<Either<Failure, List<Branch>>> changes;
  late BranchCubit cubit;
  final admin = buildUserWithRole(UserRole.admin);
  final branch = buildBranch();
  const failure = Failure.validation(FailureCode.invalidBranchId);

  setUpAll(() => registerFallbackValue(buildBranch()));

  setUp(() {
    branches = MockBranchRepository();
    shipping = MockShippingRepository();
    changes = StreamController<Either<Failure, List<Branch>>>.broadcast(
      sync: true,
    );
    cubit = BranchCubit(
      getAllBranchesUseCase: GetAllBranchesUseCase(branches),
      changeBranchStatusUseCase: ChangeBranchStatusUseCase(branches),
      getBranchesWithConfiguredShippingUseCase:
          GetBranchesWithConfiguredShippingUseCase(shipping),
      watchBranchesUseCase: WatchBranchesUseCase(branches),
      getBranchesWithConfiguredShippingRatesUseCase:
          GetBranchesWithConfiguredShippingRatesUseCase(branches),
    );
    when(branches.getAll).thenReturn(TaskEither.right([branch]));
    when(shipping.getBranchesWithConfiguredShipping)
        .thenReturn(TaskEither.right({'b1'}));
    when(branches.getBranchesWithConfiguredRates)
        .thenReturn(TaskEither.right({'b1'}));
    when(branches.watchAll).thenAnswer((_) => changes.stream);
    when(() => branches.getById('b1')).thenReturn(TaskEither.right(branch));
  });

  tearDown(() async {
    await cubit.close();
    await changes.close();
  });

  group('loadBranches', () {
    test('carga sucursales y configuraciones', () async {
      await cubit.loadBranches();

      expect(cubit.state.branches, [branch]);
      expect(cubit.state.branchesWithShippingConfigured, {'b1'});
      expect(cubit.state.branchesWithRatesConfigured, {'b1'});
      expect(cubit.state.isLoading, isFalse);
    });

    test('muestra el error si fallan las sucursales', () async {
      when(branches.getAll).thenReturn(TaskEither.left(failure));

      await cubit.loadBranches();

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.isLoading, isFalse);
    });

    test('si falla una configuración, las sucursales se cargan igual', () async {
      when(shipping.getBranchesWithConfiguredShipping)
          .thenReturn(TaskEither.left(failure));

      await cubit.loadBranches();

      expect(cubit.state.branches, [branch]);
      expect(cubit.state.branchesWithShippingConfigured, isEmpty);
    });
  });

  group('changeBranchStatus', () {
    Future<void> change() => cubit.changeBranchStatus(
      currentUser: admin,
      branchId: 'b1',
      newState: false,
    );

    test('reemplaza la sucursal actualizada', () async {
      final inactive = buildBranch(active: false);
      when(() => branches.update(inactive))
          .thenReturn(TaskEither.right(inactive));
      await cubit.loadBranches();

      await change();

      expect(cubit.state.branches, [inactive]);
      expect(cubit.state.branchProcessingId, isNull);
    });

    test('conserva la lista si falla', () async {
      when(() => branches.update(any())).thenReturn(TaskEither.left(failure));
      await cubit.loadBranches();

      await change();

      expect(cubit.state.branches, [branch]);
      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.branchProcessingId, isNull);
    });

    test('un doble toque cambia el estado una sola vez', () async {
      final response = Completer<Either<Failure, Branch>>();
      when(() => branches.update(any()))
          .thenReturn(TaskEither(() => response.future));
      await cubit.loadBranches();

      final firstTap = change();
      final secondTap = change();
      response.complete(right(buildBranch(active: false)));
      await Future.wait([firstTap, secondTap]);

      verify(() => branches.update(any())).called(1);
    });
  });

  group('tiempo real', () {
    test('actualiza la lista con los cambios', () {
      cubit.startRealtime();

      changes.add(right([branch]));

      expect(cubit.state.branches, [branch]);
    });

    test('muestra el error del canal', () {
      cubit.startRealtime();

      changes.add(left(failure));

      expect(cubit.state.errorMessage, isNotNull);
    });

    test('llamarlo dos veces escucha una sola vez', () {
      cubit.startRealtime();
      cubit.startRealtime();

      verify(() => branches.watchAll()).called(1);
    });

    test('deja de actualizar tras stopRealtime', () async {
      cubit.startRealtime();
      await cubit.stopRealtime();

      changes.add(right([branch]));

      expect(cubit.state.branches, isEmpty);
    });
  });
}
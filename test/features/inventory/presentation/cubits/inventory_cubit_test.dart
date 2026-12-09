import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/entities/inventory.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/use_cases/decrease_stock_use_case.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/use_cases/get_inventory_by_branch_use_case.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/use_cases/increase_stock_use_case.dart';
import 'package:fruti_express_jahr_admin/features/inventory/presentation/cubits/inventory_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockInventoryRepository repository;
  late InventoryCubit cubit;
  final admin = buildUserWithRole(UserRole.admin);
  final first = [buildInventory()];
  final second = [buildInventory().copyWith(branchId: 'b2')];
  const failure = Failure.validation(FailureCode.branchIdRequired);

  setUp(() {
    repository = MockInventoryRepository();
    cubit = InventoryCubit(
      getInventoryByBranchUseCase: GetInventoryByBranchUseCase(repository),
      increaseStockUseCase: IncreaseStockUseCase(repository),
      decreaseStockUseCase: DecreaseStockUseCase(repository),
    );
    when(() => repository.getByBranch('b1'))
        .thenReturn(TaskEither.right(first));
    when(() => repository.getByBranch('b2'))
        .thenReturn(TaskEither.right(second));
  });

  tearDown(() => cubit.close());

  void stubAdjust(int change, TaskEither<Failure, Unit> response) {
    when(
      () => repository.adjustStockAtomically(
        productId: 'p1',
        branchId: 'b1',
        quantityChange: change,
      ),
    ).thenReturn(response);
  }

  Future<void> adjust({bool isIncrease = true}) => cubit.adjustManualStock(
    currentUser: admin,
    productId: 'p1',
    branchId: 'b1',
    quantity: 2,
    isIncrease: isIncrease,
  );

  test('carga el inventario', () async {
    await cubit.loadInventory('b1');

    expect(cubit.state.inventory, first);
    expect(cubit.state.isLoading, isFalse);
  });

  test('no muestra el inventario anterior si la carga falla', () async {
    when(() => repository.getByBranch('b2'))
        .thenReturn(TaskEither.left(failure));
    await cubit.loadInventory('b1');

    await cubit.loadInventory('b2');

    expect(cubit.state.inventory, isEmpty);
    expect(cubit.state.errorMessage, isNotNull);
  });

  test('ignora una carga atrasada de otra sucursal', () async {
    final response = Completer<Either<Failure, List<Inventory>>>();
    when(() => repository.getByBranch('b1'))
        .thenReturn(TaskEither(() => response.future));

    final slow = cubit.loadInventory('b1');
    await cubit.loadInventory('b2');
    response.complete(right(first));
    await slow;

    expect(cubit.state.inventory, second);
  });

  test('suma stock y recarga', () async {
    stubAdjust(2, TaskEither.right(unit));
    await cubit.loadInventory('b1');

    await adjust();

    verify(() => repository.getByBranch('b1')).called(2);
    expect(cubit.state.processingProductId, isNull);
  });

  test('muestra el error si no se puede restar', () async {
    stubAdjust(-2, TaskEither.left(failure));
    await cubit.loadInventory('b1');

    await adjust(isIncrease: false);

    expect(cubit.state.operationError, isNotNull);
    expect(cubit.state.processingProductId, isNull);
  });

  test('un doble toque ajusta una sola vez', () async {
    final response = Completer<Either<Failure, Unit>>();
    stubAdjust(2, TaskEither(() => response.future));
    await cubit.loadInventory('b1');

    final firstTap = adjust();
    final secondTap = adjust();
    response.complete(right(unit));
    await Future.wait([firstTap, secondTap]);

    verify(
      () => repository.adjustStockAtomically(
        productId: 'p1',
        branchId: 'b1',
        quantityChange: 2,
      ),
    ).called(1);
  });

  test('no regresa a la sucursal anterior al terminar un ajuste', () async {
    final response = Completer<Either<Failure, Unit>>();
    stubAdjust(2, TaskEither(() => response.future));
    await cubit.loadInventory('b1');

    final adjusting = adjust();
    await cubit.loadInventory('b2');
    response.complete(right(unit));
    await adjusting;

    expect(cubit.state.branchId, 'b2');
    expect(cubit.state.inventory, second);
  });
}
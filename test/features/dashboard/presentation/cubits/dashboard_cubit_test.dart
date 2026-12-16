import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/domain/use_cases/get_dashboard_summary_use_case.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/presentation/cubits/dashboard_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/repositories/order_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockOrderRepository extends Mock implements OrderRepository {}

void main() {
  late _MockOrderRepository repository;
  late DashboardCubit cubit;

  void stubBranch(
    String id, {
    int pending = 1,
    int confirmed = 2,
    int preparing = 3,
    int onTheWay = 4,
    int sales = 5000,
    int total = 6,
  }) {
    when(() => repository.countByStatus(id, OrderStatus.pendingPayment))
        .thenReturn(TaskEither.right(pending));
    when(() => repository.countByStatus(id, OrderStatus.confirmed))
        .thenReturn(TaskEither.right(confirmed));
    when(() => repository.countByStatus(id, OrderStatus.preparing))
        .thenReturn(TaskEither.right(preparing));
    when(() => repository.countByStatus(id, OrderStatus.onTheWay))
        .thenReturn(TaskEither.right(onTheWay));
    when(() => repository.getTodaysSales(id))
        .thenReturn(TaskEither.right(sales));
    when(() => repository.countTodaysOrders(id))
        .thenReturn(TaskEither.right(total));
  }

  setUp(() {
    repository = _MockOrderRepository();
    cubit = DashboardCubit(
      getDashboardSummaryUseCase: GetDashboardSummaryUseCase(repository),
    );
    stubBranch('b1');
  });

  tearDown(() => cubit.close());

  test('carga el resumen de la sucursal', () async {
    await cubit.loadSummary('b1');

    final summary = cubit.state.summary!;
    expect(summary.pendingOrders, 1);
    expect(summary.confirmedOrders, 2);
    expect(summary.preparingOrders, 3);
    expect(summary.onTheWayOrders, 4);
    expect(summary.todaysSales, 5000);
    expect(summary.todaysTotalOrders, 6);
    expect(cubit.state.branchId, 'b1');
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.errorMessage, isNull);
  });

  test('si falla, muestra el error y no deja un resumen', () async {
    when(() => repository.getTodaysSales('b1')).thenReturn(
      TaskEither.left(const Failure.server(FailureCode.genericError)),
    );

    await cubit.loadSummary('b1');

    expect(cubit.state.summary, isNull);
    expect(cubit.state.errorMessage, isNotNull);
    expect(cubit.state.isLoading, isFalse);
  });

  test('una sucursal vacía muestra el error de validación', () async {
    await cubit.loadSummary('   ');

    expect(cubit.state.summary, isNull);
    expect(cubit.state.errorMessage, isNotNull);
    verifyZeroInteractions(repository);
  });

  test('al cambiar de sucursal quita el resumen anterior mientras carga',
      () async {
    final slow = Completer<Either<Failure, int>>();
    stubBranch('b2', pending: 9);
    when(() => repository.getTodaysSales('b2'))
        .thenReturn(TaskEither(() => slow.future));
    await cubit.loadSummary('b1');

    final loading = cubit.loadSummary('b2');

    expect(cubit.state.summary, isNull);
    expect(cubit.state.isLoading, isTrue);
    expect(cubit.state.branchId, 'b2');

    slow.complete(right(7000));
    await loading;

    expect(cubit.state.summary!.pendingOrders, 9);
    expect(cubit.state.summary!.todaysSales, 7000);
  });

  test('al refrescar la misma sucursal conserva el resumen mientras carga',
      () async {
    final slow = Completer<Either<Failure, int>>();
    await cubit.loadSummary('b1');
    when(() => repository.getTodaysSales('b1'))
        .thenReturn(TaskEither(() => slow.future));

    final refreshing = cubit.loadSummary('b1');

    expect(cubit.state.summary, isNotNull);
    expect(cubit.state.isLoading, isTrue);

    slow.complete(right(8000));
    await refreshing;

    expect(cubit.state.summary!.todaysSales, 8000);
    expect(cubit.state.isLoading, isFalse);
  });

  test('una respuesta atrasada no pisa la sucursal nueva', () async {
    final slow = Completer<Either<Failure, int>>();
    when(() => repository.getTodaysSales('b1'))
        .thenReturn(TaskEither(() => slow.future));
    stubBranch('b2', pending: 9);

    final first = cubit.loadSummary('b1');
    await cubit.loadSummary('b2');
    slow.complete(right(1));
    await first;

    expect(cubit.state.branchId, 'b2');
    expect(cubit.state.summary!.pendingOrders, 9);
  });
}
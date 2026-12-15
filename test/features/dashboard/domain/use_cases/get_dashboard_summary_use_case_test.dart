import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/domain/use_cases/get_dashboard_summary_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/order_status.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/repositories/order_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockOrderRepository extends Mock implements OrderRepository {}

void main() {
  late _MockOrderRepository repository;
  late GetDashboardSummaryUseCase useCase;

  setUp(() {
    repository = _MockOrderRepository();
    useCase = GetDashboardSummaryUseCase(repository);
    when(
      () => repository.countByStatus('b1', OrderStatus.pendingPayment),
    ).thenReturn(TaskEither.right(3));
    when(
      () => repository.countByStatus('b1', OrderStatus.confirmed),
    ).thenReturn(TaskEither.right(4));
    when(
      () => repository.countByStatus('b1', OrderStatus.preparing),
    ).thenReturn(TaskEither.right(2));
    when(
      () => repository.countByStatus('b1', OrderStatus.onTheWay),
    ).thenReturn(TaskEither.right(1));
    when(
      () => repository.getTodaysSales('b1'),
    ).thenReturn(TaskEither.right(125000));
    when(
      () => repository.countTodaysOrders('b1'),
    ).thenReturn(TaskEither.right(9));
  });

  test('arma el resumen con los seis datos', () async {
    final summary = (await useCase.execute('b1').run()).toNullable()!;

    expect(summary.pendingOrders, 3);
    expect(summary.confirmedOrders, 4);
    expect(summary.preparingOrders, 2);
    expect(summary.onTheWayOrders, 1);
    expect(summary.todaysSales, 125000);
    expect(summary.todaysTotalOrders, 9);
  });

  test('consulta cada dato una sola vez', () async {
    await useCase.execute('b1').run();

    verify(
      () => repository.countByStatus('b1', OrderStatus.pendingPayment),
    ).called(1);
    verify(
      () => repository.countByStatus('b1', OrderStatus.confirmed),
    ).called(1);
    verify(
      () => repository.countByStatus('b1', OrderStatus.preparing),
    ).called(1);
    verify(
      () => repository.countByStatus('b1', OrderStatus.onTheWay),
    ).called(1);
    verify(() => repository.getTodaysSales('b1')).called(1);
    verify(() => repository.countTodaysOrders('b1')).called(1);
  });

  test('quita los espacios del id de la sucursal', () async {
    final result = await useCase.execute(' b1 ').run();

    expect(result.isRight(), isTrue);
  });

  test('rechaza una sucursal vacía sin consultar nada', () async {
    final result = await useCase.execute('   ').run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidArgument),
    );
    verifyZeroInteractions(repository);
  });

  test('si falla un dato, todo el resumen falla con ese error', () async {
    const failure = Failure.server(FailureCode.genericError);
    when(
      () => repository.getTodaysSales('b1'),
    ).thenReturn(TaskEither.left(failure));

    final result = await useCase.execute('b1').run();

    expect(result.getLeft().toNullable(), failure);
  });
}

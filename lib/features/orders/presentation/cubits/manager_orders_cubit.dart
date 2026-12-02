import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/utils/failure_translator.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/cancellation_reason.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/assign_driver_and_prepare_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/cancel_cash_order_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/confirm_cash_order_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/watch_branch_orders_use_case.dart';
import 'manager_orders_state.dart';

class ManagerOrdersCubit extends Cubit<ManagerOrdersState> {
  final WatchBranchOrdersUseCase _watchBranchOrders;
  final ConfirmCashOrderUseCase _confirmCashOrder;
  final CancelCashOrderUseCase _cancelCashOrder;
  final AssignDriverAndPrepareUseCase _assignDriverAndPrepare;

  StreamSubscription<Either<Failure, List<Order>>>? _subscription;
  String? _branchId;

  ManagerOrdersCubit({
    required WatchBranchOrdersUseCase watchBranchOrdersUseCase,
    required ConfirmCashOrderUseCase confirmCashOrderUseCase,
    required CancelCashOrderUseCase cancelCashOrderUseCase,
    required AssignDriverAndPrepareUseCase assignDriverAndPrepareUseCase,
  }) : _watchBranchOrders = watchBranchOrdersUseCase,
       _confirmCashOrder = confirmCashOrderUseCase,
       _cancelCashOrder = cancelCashOrderUseCase,
       _assignDriverAndPrepare = assignDriverAndPrepareUseCase,
       super(const ManagerOrdersState());

  void startWatching(String branchId) {
    // Mismo local y ya con datos: se vuelve a suscribir sin vaciar la lista.
    final keepsData =
        _branchId == branchId && state.status == ManagerOrdersStatus.ready;
    _branchId = branchId;

    _subscription?.cancel();

    emit(
      keepsData
          ? state.copyWith(errorMessage: null)
          : const ManagerOrdersState(status: ManagerOrdersStatus.loading),
    );

    _subscription = _watchBranchOrders.execute(branchId).listen(_onEvent);
  }

  void stopWatching() {
    _subscription?.cancel();
    _subscription = null;
    _branchId = null;
  }

  void _onEvent(Either<Failure, List<Order>> event) {
    if (isClosed) return;

    event.fold(
      (failure) {
        final message = translateFailure(failure);
        if (state.status == ManagerOrdersStatus.ready) {
          // Ya hay datos: se conserva la lista y solo se avisa.
          emit(state.copyWith(errorMessage: message));
        } else {
          emit(
            state.copyWith(
              status: ManagerOrdersStatus.failure,
              errorMessage: message,
            ),
          );
        }
      },
      (orders) => emit(
        state.copyWith(
          status: ManagerOrdersStatus.ready,
          orders: orders,
          errorMessage: null,
        ),
      ),
    );
  }

  Future<void> confirmOrder(String orderId) => _runAction(
    orderId,
    () => _confirmCashOrder.execute(orderId: orderId).run(),
  );

  Future<void> assignDriverAndPrepare({
    required String orderId,
    required String driverId,
  }) => _runAction(
    orderId,
    () => _assignDriverAndPrepare
        .execute(orderId: orderId, driverId: driverId)
        .run(),
  );

  Future<void> cancelOrder({
    required String orderId,
    required CancellationReason reason,
    String? note,
  }) => _runAction(
    orderId,
    () => _cancelCashOrder
        .execute(orderId: orderId, reason: reason, note: note)
        .run(),
  );

  /// Ejecuta una acción sobre un pedido. Nunca quita la lista de pantalla:
  /// si falla, solo deja el mensaje. Los cambios reales llegan por el stream.
  Future<void> _runAction(
    String orderId,
    Future<Either<Failure, Unit>> Function() action,
  ) async {
    if (state.status != ManagerOrdersStatus.ready ||
        state.processingOrderId != null) {
      return;
    }

    emit(state.copyWith(processingOrderId: orderId, errorMessage: null));

    final result = await action();
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          processingOrderId: null,
          errorMessage: translateFailure(failure),
        ),
      ),
      (_) => emit(state.copyWith(processingOrderId: null)),
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}

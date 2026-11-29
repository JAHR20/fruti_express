// cubit/refund_cubit.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fruti_express_jahr_admin/core/utils/failure_translator.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/enums/refund_reason.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/use_cases/get_order_refunds_use_case.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/use_cases/request_refund_use_case.dart';
import 'refund_state.dart';

class RefundCubit extends Cubit<RefundState> {
  final RequestRefundUseCase _requestRefundUseCase;
  final GetOrderRefundsUseCase _getOrderRefundsUseCase;

  RefundCubit({
    required RequestRefundUseCase requestRefundUseCase,
    required GetOrderRefundsUseCase getOrderRefundsUseCase,
  })  : _requestRefundUseCase = requestRefundUseCase,
        _getOrderRefundsUseCase = getOrderRefundsUseCase,
        super(const RefundState());

  Future<void> load(String orderId) async {
    emit(state.copyWith(isLoading: true, errorMessage: null));

    final result = await _getOrderRefundsUseCase.execute(orderId: orderId).run();
    if (isClosed) return;

    result.fold(
      (failure) => emit(
        state.copyWith(isLoading: false, errorMessage: translateFailure(failure)),
      ),
      (refunds) => emit(state.copyWith(isLoading: false, refunds: refunds)),
    );
  }

  Future<void> submit({
    required String orderId,
    required int amount,
    required RefundReason reason,
    String? note,
  }) async {
    if (state.isSubmitting) return;

    emit(state.copyWith(
      isSubmitting: true,
      errorMessage: null,
      lastResult: null,
    ));

    final result = await _requestRefundUseCase
        .execute(orderId: orderId, amount: amount, reason: reason, note: note)
        .run();
    if (isClosed) return;

    result.fold(
      (failure) => emit(state.copyWith(
        isSubmitting: false,
        errorMessage: translateFailure(failure),
      )),
      (refund) => emit(state.copyWith(isSubmitting: false, lastResult: refund)),
    );

    // Recarga el historial, haya salido bien o haya quedado pendiente.
    if (!isClosed) await load(orderId);
  }
}
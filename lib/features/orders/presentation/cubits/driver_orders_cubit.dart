import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fpdart/fpdart.dart' hide Order;
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/utils/failure_translator.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/entities/order.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/enums/delivery_failure_reason.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/confirm_delivery_params.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/confirm_delivery_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/depart_for_delivery_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/fail_delivery_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/upload_delivery_evidence_use_case.dart';
import 'package:fruti_express_jahr_admin/features/orders/domain/use_cases/watch_driver_orders_use_case.dart';
import 'driver_orders_state.dart';

class DriverOrdersCubit extends Cubit<DriverOrdersState> {
  final WatchDriverOrdersUseCase _watchOrdersUseCase;
  final DepartForDeliveryUseCase _departForDeliveryUseCase;
  final ConfirmDeliveryUseCase _confirmDeliveryUseCase;
  final UploadDeliveryEvidenceUseCase _uploadEvidenceUseCase;
  final FailDeliveryUseCase _failDeliveryUseCase;

  StreamSubscription<Either<Failure, List<Order>>>? _subscription;
  String? _driverId;

  DriverOrdersCubit({
    required WatchDriverOrdersUseCase watchOrdersUseCase,
    required DepartForDeliveryUseCase departForDeliveryUseCase,
    required ConfirmDeliveryUseCase confirmDeliveryUseCase,
    required UploadDeliveryEvidenceUseCase uploadEvidenceUseCase,
    required FailDeliveryUseCase failDeliveryUseCase,
  }) : _watchOrdersUseCase = watchOrdersUseCase,
       _departForDeliveryUseCase = departForDeliveryUseCase,
       _confirmDeliveryUseCase = confirmDeliveryUseCase,
       _uploadEvidenceUseCase = uploadEvidenceUseCase,
       _failDeliveryUseCase = failDeliveryUseCase,
       super(const DriverOrdersState());

  void startWatching(String driverId) {
    // Mismo repartidor y ya con datos: se vuelve a suscribir sin vaciar la lista.
    final keepsData =
        _driverId == driverId && state.status == DriverOrdersStatus.ready;
    _driverId = driverId;

    _subscription?.cancel();

    emit(
      keepsData
          ? state.copyWith(errorMessage: null)
          : const DriverOrdersState(status: DriverOrdersStatus.loading),
    );

    _subscription = _watchOrdersUseCase.execute(driverId).listen(_onEvent);
  }

  void stopWatching() {
    _subscription?.cancel();
    _subscription = null;
    _driverId = null;
  }

  void _onEvent(Either<Failure, List<Order>> event) {
    if (isClosed) return;

    event.fold(
      (failure) {
        final message = translateFailure(failure);
        if (state.status == DriverOrdersStatus.ready) {
          // Ya hay datos: se conserva la lista y solo se avisa.
          emit(state.copyWith(errorMessage: message));
        } else {
          emit(
            state.copyWith(
              status: DriverOrdersStatus.failure,
              errorMessage: message,
            ),
          );
        }
      },
      (orders) => emit(
        state.copyWith(
          status: DriverOrdersStatus.ready,
          orders: orders,
          errorMessage: null,
        ),
      ),
    );
  }

  Future<void> departForDelivery(String orderId) async {
    if (!_begin(orderId)) return;

    final result = await _departForDeliveryUseCase.execute(orderId).run();
    if (isClosed) return;

    result.fold(_fail, (updated) {
      emit(
        state.copyWith(
          processingOrderId: null,
          orders: [
            for (final order in state.orders)
              order.id == updated.id ? updated : order,
          ],
        ),
      );
    });
  }

  Future<void> confirmDelivery({
    required String orderId,
    String? confirmationCode,
    String? photoPath,
  }) async {
    if (!_begin(orderId)) return;

    String? evidenceUrl;
    if (photoPath != null) {
      final upload = await _uploadEvidenceUseCase
          .execute(photoPath: photoPath, orderId: orderId)
          .run();
      if (isClosed) return;

      final uploadFailure = upload.fold<Failure?>((failure) => failure, (url) {
        evidenceUrl = url;
        return null;
      });
      if (uploadFailure != null) {
        _fail(uploadFailure);
        return;
      }
    }

    final result = await _confirmDeliveryUseCase
        .execute(
          ConfirmDeliveryParams(
            orderId: orderId,
            confirmationCode: confirmationCode,
            evidenceUrl: evidenceUrl,
          ),
        )
        .run();
    if (isClosed) return;

    // El pedido entregado sale de la lista por el stream.
    result.fold(_fail, (_) => emit(state.copyWith(processingOrderId: null)));
  }

  Future<void> failDelivery({
    required String orderId,
    required DeliveryFailureReason reason,
    String? note,
  }) async {
    if (!_begin(orderId)) return;

    final result = await _failDeliveryUseCase
        .execute(orderId: orderId, reason: reason, note: note)
        .run();
    if (isClosed) return;

    // El pedido cancelado desaparece de la lista por el stream.
    result.fold(_fail, (_) => emit(state.copyWith(processingOrderId: null)));
  }

  /// Marca el pedido como "en curso". Devuelve false si no se puede empezar:
  /// no hay datos todavía o ya hay otra acción en marcha.
  bool _begin(String orderId) {
    if (state.status != DriverOrdersStatus.ready ||
        state.processingOrderId != null) {
      return false;
    }
    emit(state.copyWith(processingOrderId: orderId, errorMessage: null));
    return true;
  }

  /// Un fallo nunca quita la lista: solo libera el pedido y deja el mensaje.
  void _fail(Failure failure) {
    emit(
      state.copyWith(
        processingOrderId: null,
        errorMessage: translateFailure(failure),
      ),
    );
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
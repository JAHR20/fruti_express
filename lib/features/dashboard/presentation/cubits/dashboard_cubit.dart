import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fruti_express_jahr_admin/core/utils/failure_translator.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/domain/use_cases/get_dashboard_summary_use_case.dart';

import 'dashboard_state.dart';

class DashboardCubit extends Cubit<DashboardState> {
  final GetDashboardSummaryUseCase _getDashboardSummaryUseCase;

  DashboardCubit({
    required GetDashboardSummaryUseCase getDashboardSummaryUseCase,
  })  : _getDashboardSummaryUseCase = getDashboardSummaryUseCase,
        super(const DashboardState());

  int _requestId = 0;

  /// Carga el resumen de una sucursal. Al cambiar de sucursal se quita el
  /// resumen anterior para no mostrar números de otra; al refrescar la misma
  /// se conserva mientras carga.
  Future<void> loadSummary(String branchId) async {
    final requestId = ++_requestId;
    final isSameBranch = branchId == state.branchId;

    emit(
      state.copyWith(
        isLoading: true,
        errorMessage: null,
        branchId: branchId,
        summary: isSameBranch ? state.summary : null,
      ),
    );

    final result = await _getDashboardSummaryUseCase.execute(branchId).run();
    if (isClosed || requestId != _requestId) return;

    result.fold(
      (failure) => emit(
        state.copyWith(
          isLoading: false,
          errorMessage: translateFailure(failure),
        ),
      ),
      (summary) => emit(
        state.copyWith(
          isLoading: false,
          summary: summary,
          errorMessage: null,
        ),
      ),
    );
  }
}
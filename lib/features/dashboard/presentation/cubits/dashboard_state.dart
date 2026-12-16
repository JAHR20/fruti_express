import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/domain/entities/dashboard_summary.dart';

part 'dashboard_state.freezed.dart';

@freezed
abstract class DashboardState with _$DashboardState {
  const factory DashboardState({
    DashboardSummary? summary,
    @Default(false) bool isLoading,
    String? branchId,
    String? errorMessage,
  }) = _DashboardState;
}
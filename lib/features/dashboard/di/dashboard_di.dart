import 'package:fruti_express_jahr_admin/features/dashboard/domain/use_cases/get_dashboard_summary_use_case.dart';
import 'package:fruti_express_jahr_admin/features/dashboard/presentation/cubits/dashboard_cubit.dart';
import 'package:get_it/get_it.dart';

void initDashboard(GetIt sl) {
  // --- CASOS DE USO ---
  sl.registerLazySingleton(() => GetDashboardSummaryUseCase(sl()));

  // --- CUBITS ---
  sl.registerFactory<DashboardCubit>(
    () => DashboardCubit(getDashboardSummaryUseCase: sl()),
  );
}
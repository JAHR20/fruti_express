
import 'package:fruti_express_jahr_admin/features/refunds/data/datasources/refund_remote_data_source.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/datasources/refund_remote_data_source_impl.dart';
import 'package:fruti_express_jahr_admin/features/refunds/data/repositories_impl/refund_repository_impl.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/repositories/refund_repository.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/use_cases/get_order_refunds_use_case.dart';
import 'package:fruti_express_jahr_admin/features/refunds/domain/use_cases/request_refund_use_case.dart';
import 'package:fruti_express_jahr_admin/features/refunds/presentation/cubits/refund_cubit.dart';
import 'package:get_it/get_it.dart';

void initRefunds(GetIt sl) {
  // Casos de uso
  sl.registerLazySingleton(() => RequestRefundUseCase(sl()));
  sl.registerLazySingleton(() => GetOrderRefundsUseCase(sl()));

  // Repositorios
  sl.registerLazySingleton<RefundRepository>(
    () => RefundRepositoryImpl(sl()),
  );

  // Datasources
  sl.registerLazySingleton<RefundRemoteDataSource>(
    () => RefundRemoteDataSourceImpl(sl()),
  );

  // Cubits
  sl.registerFactory(
    () => RefundCubit(
      requestRefundUseCase: sl(),
      getOrderRefundsUseCase: sl(),
    ),
  );
}
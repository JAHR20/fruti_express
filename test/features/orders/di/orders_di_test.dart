import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/customer_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/driver_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/drivers_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/manager_orders_cubit.dart';
import 'package:fruti_express_jahr_admin/features/orders/presentation/cubits/order_cubit.dart';
import '../../../helpers/di_test_setup.dart';

void main() {
  setUp(() async => initTestDi());
  tearDown(() async => di.sl.reset());

  group('DI de orders', () {
    test('resuelve CustomerOrdersCubit', () {
      expect(() => di.sl<CustomerOrdersCubit>(), returnsNormally);
    });
    test('resuelve DriverOrdersCubit', () {
      expect(() => di.sl<DriverOrdersCubit>(), returnsNormally);
    });
    test('resuelve DriversCubit', () {
      expect(() => di.sl<DriversCubit>(), returnsNormally);
    });
    test('resuelve ManagerOrdersCubit', () {
      expect(() => di.sl<ManagerOrdersCubit>(), returnsNormally);
    });
    test('resuelve OrderCubit', () {
      expect(() => di.sl<OrderCubit>(), returnsNormally);
    });
  });
}

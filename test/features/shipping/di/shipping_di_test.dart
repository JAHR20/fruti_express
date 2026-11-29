import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:fruti_express_jahr_admin/features/shipping/presentation/cubits/customer_coordinator_cubit.dart';
import 'package:fruti_express_jahr_admin/features/shipping/presentation/cubits/customer_shipping_cubit.dart';
import 'package:fruti_express_jahr_admin/features/shipping/presentation/cubits/shipping_admin_cubit.dart';
import '../../../helpers/di_test_setup.dart';

void main() {
  setUp(() async => initTestDi());
  tearDown(() async => di.sl.reset());

  group('DI de shipping', () {
    test('resuelve CustomerCoordinatorCubit', () {
      expect(() => di.sl<CustomerCoordinatorCubit>(), returnsNormally);
    });
    test('resuelve CustomerShippingCubit', () {
      expect(() => di.sl<CustomerShippingCubit>(), returnsNormally);
    });
    test('resuelve ShippingAdminCubit', () {
      expect(() => di.sl<ShippingAdminCubit>(), returnsNormally);
    });
  });
}

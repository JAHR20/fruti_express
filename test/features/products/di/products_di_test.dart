import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:fruti_express_jahr_admin/features/products/presentation/admin/cubits/admin_products_cubit.dart';
import 'package:fruti_express_jahr_admin/features/products/presentation/customer/cubits/customer_products_cubit.dart';
import '../../../helpers/di_test_setup.dart';

void main() {
  setUp(() async => initTestDi());
  tearDown(() async => di.sl.reset());

  group('DI de products', () {
    test('resuelve AdminProductsCubit', () {
      expect(() => di.sl<AdminProductsCubit>(), returnsNormally);
    });
    test('resuelve CustomerProductsCubit', () {
      expect(() => di.sl<CustomerProductsCubit>(), returnsNormally);
    });
  });
}

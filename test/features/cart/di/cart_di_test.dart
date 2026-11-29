import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:fruti_express_jahr_admin/features/cart/presentation/cubits/cart_cubit.dart';
import '../../../helpers/di_test_setup.dart';

void main() {
  setUp(() async => initTestDi());
  tearDown(() async => di.sl.reset());

  group('DI de cart', () {
    test('resuelve CartCubit', () {
      expect(() => di.sl<CartCubit>(), returnsNormally);
    });
  });
}

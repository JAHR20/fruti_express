import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:fruti_express_jahr_admin/features/banners/presentation/cubits/promo_banner_cubit.dart';
import '../../../helpers/di_test_setup.dart';

void main() {
  setUp(() async => initTestDi());
  tearDown(() async => di.sl.reset());

  group('DI de banners', () {
    test('resuelve PromoBannerCubit', () {
      expect(() => di.sl<PromoBannerCubit>(), returnsNormally);
    });
  });
}

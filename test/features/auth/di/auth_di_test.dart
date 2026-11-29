import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/delete_account_cubit.dart';
import '../../../helpers/di_test_setup.dart';

void main() {
  setUp(() async => initTestDi());
  tearDown(() async => di.sl.reset());

  group('DI de auth', () {
    test('resuelve AuthCubit', () {
      expect(() => di.sl<AuthCubit>(), returnsNormally);
    });
    test('resuelve DeleteAccountCubit', () {
      expect(() => di.sl<DeleteAccountCubit>(), returnsNormally);
    });
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/edit_profile_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/users_cubit.dart';
import '../../../helpers/di_test_setup.dart';

void main() {
  setUp(() async => initTestDi());
  tearDown(() async => di.sl.reset());

  group('DI de users', () {
    test('resuelve EditProfileCubit', () {
      expect(() => di.sl<EditProfileCubit>(), returnsNormally);
    });
    test('resuelve UsersCubit', () {
      expect(() => di.sl<UsersCubit>(), returnsNormally);
    });
  });
}

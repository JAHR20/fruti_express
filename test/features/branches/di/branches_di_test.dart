import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/wizard_branch_cubit.dart';
import '../../../helpers/di_test_setup.dart';

void main() {
  setUp(() async => initTestDi());
  tearDown(() async => di.sl.reset());

  group('DI de branches', () {
    test('resuelve BranchCubit', () {
      expect(() => di.sl<BranchCubit>(), returnsNormally);
    });
    test('resuelve WizardBranchCubit', () {
      expect(() => di.sl<WizardBranchCubit>(), returnsNormally);
    });
  });
}

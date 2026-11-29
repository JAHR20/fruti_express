import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/di/injection_container.dart'
    as di;
import 'package:fruti_express_jahr_admin/features/payments/presentation/cubits/card_payment_cubit.dart';
import 'package:fruti_express_jahr_admin/features/payments/presentation/cubits/payment_verification_cubit.dart';
import '../../../helpers/di_test_setup.dart';

void main() {
  setUp(() async => initTestDi());
  tearDown(() async => di.sl.reset());

  group('DI de payments', () {
    test('resuelve CardPaymentCubit', () {
      expect(() => di.sl<CardPaymentCubit>(), returnsNormally);
    });
    test('resuelve PaymentVerificationCubit', () {
      expect(() => di.sl<PaymentVerificationCubit>(), returnsNormally);
    });
  });
}

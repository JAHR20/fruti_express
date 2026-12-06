import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/entities/coupon.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/repositories/coupon_repository.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/use_cases/validate_and_apply_coupon_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/failure_helpers.dart';
import '../../../../helpers/fakes.dart';

class MockCouponRepository extends Mock implements CouponRepository {}

void main() {
  late MockCouponRepository repository;
  late ValidateAndApplyCouponUseCase useCase;

  setUp(() {
    repository = MockCouponRepository();
    useCase = ValidateAndApplyCouponUseCase(repository);
  });

  void stubCoupon(String code, Coupon? coupon) {
    when(() => repository.getCouponByCode(code))
        .thenReturn(TaskEither.right(coupon));
  }

  Future<Either<Failure, Coupon>> run(String code, int subtotal) =>
      useCase.execute(code: code, cartSubtotal: subtotal).run();

  Future<Failure> failureOf(String code, int subtotal) async =>
      (await run(code, subtotal)).fold<Failure>(
        (failure) => failure,
        (_) => fail('Debía fallar'),
      );

  test('un cupón válido y con monto suficiente se aplica', () async {
    final coupon = buildCoupon(minPurchaseAmount: 10000);
    stubCoupon('PROMO10', coupon);

    final result = await run('PROMO10', 15000);

    expect(result, Right<Failure, Coupon>(coupon));
  });

  group('código', () {
    test('un código vacío falla sin consultar el servidor', () async {
      final failure = await failureOf('   ', 15000);

      expect(failure, const Failure.badRequest(FailureCode.emptyCouponCode));
      verifyNever(() => repository.getCouponByCode(any()));
    });

    test('se consulta sin espacios y en mayúsculas', () async {
      stubCoupon('PROMO10', buildCoupon());

      final result = await run('  promo10 ', 15000);

      expect(result.isRight(), isTrue);
      verify(() => repository.getCouponByCode('PROMO10')).called(1);
    });

    test('un código que no existe es "cupón no encontrado"', () async {
      stubCoupon('NOEXISTE', null);

      final failure = await failureOf('noexiste', 15000);

      expect(failure, const Failure.notFound(FailureCode.couponNotFound));
    });

    test('si falla la consulta, devuelve ese fallo', () async {
      when(() => repository.getCouponByCode('PROMO10')).thenReturn(
        TaskEither.left(const Failure.server(FailureCode.networkConnectionFailed)),
      );

      final failure = await failureOf('PROMO10', 15000);

      expect(codeOf(failure), FailureCode.networkConnectionFailed);
    });
  });

  group('estado del cupón', () {
    test('un cupón desactivado es "expirado o no disponible"', () async {
      stubCoupon('PROMO10', buildCoupon(isActive: false));

      final failure = await failureOf('PROMO10', 15000);

      expect(
        failure,
        const Failure.badRequest(FailureCode.couponExpiredOrInactive),
      );
    });

    test('un cupón vencido es "expirado o no disponible"', () async {
      stubCoupon(
        'PROMO10',
        buildCoupon(
          validFrom: DateTime.now().subtract(const Duration(days: 10)),
          validUntil: DateTime.now().subtract(const Duration(days: 1)),
        ),
      );

      final failure = await failureOf('PROMO10', 15000);

      expect(codeOf(failure), FailureCode.couponExpiredOrInactive);
    });

    test('un cupón agotado es "expirado o no disponible"', () async {
      stubCoupon('PROMO10', buildCoupon(usageLimit: 3, usedCount: 3));

      final failure = await failureOf('PROMO10', 15000);

      expect(codeOf(failure), FailureCode.couponExpiredOrInactive);
    });
  });

  group('monto mínimo', () {
    test('por debajo del mínimo dice cuánto falta, en centavos', () async {
      stubCoupon('PROMO10', buildCoupon(minPurchaseAmount: 20000));

      final failure = await failureOf('PROMO10', 15000);

      expect(codeOf(failure), FailureCode.couponMinAmountNotMet);
      expect(paramsOf(failure), {'missingAmount': 5000});
    });

    test('justo en el mínimo sí se aplica', () async {
      stubCoupon('PROMO10', buildCoupon(minPurchaseAmount: 20000));

      final result = await run('PROMO10', 20000);

      expect(result.isRight(), isTrue);
    });

    test('si el cupón está vencido y además no llega al mínimo, avisa primero del vencimiento', () async {
      stubCoupon(
        'PROMO10',
        buildCoupon(
          isActive: false,
          minPurchaseAmount: 20000,
        ),
      );

      final failure = await failureOf('PROMO10', 15000);

      expect(codeOf(failure), FailureCode.couponExpiredOrInactive);
    });
  });
}
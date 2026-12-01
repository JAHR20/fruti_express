import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/payments/domain/entities/card_payment_result.dart';
import 'package:fruti_express_jahr_admin/features/payments/domain/repositories/payment_repository.dart';
import 'package:fruti_express_jahr_admin/features/payments/domain/use_cases/create_card_payment_use_case.dart';
import 'package:mocktail/mocktail.dart';

class MockPaymentRepository extends Mock implements PaymentRepository {}

void main() {
  late MockPaymentRepository repository;
  late CreateCardPaymentUseCase useCase;

  setUp(() {
    repository = MockPaymentRepository();
    useCase = CreateCardPaymentUseCase(repository);
  });

  Future<Either<Failure, CardPaymentResult>> run() => useCase
      .execute(
        orderId: 'o1',
        token: 'tok',
        paymentMethodId: 'visa',
        paymentTypeId: 'credit_card',
        installments: 3,
      )
      .run();

  test('pasa los datos tal cual al repositorio y devuelve su resultado', () async {
    const payment = CardPaymentResult(
      status: CardPaymentStatus.approved,
      orderId: 'o1',
    );
    when(() => repository.createCardPayment(
          orderId: 'o1',
          token: 'tok',
          paymentMethodId: 'visa',
          paymentTypeId: 'credit_card',
          installments: 3,
        )).thenReturn(TaskEither.right(payment));

    final result = await run();

    result.fold(
      (failure) => fail('No debía fallar: $failure'),
      (value) => expect(value, payment),
    );
    verify(() => repository.createCardPayment(
          orderId: 'o1',
          token: 'tok',
          paymentMethodId: 'visa',
          paymentTypeId: 'credit_card',
          installments: 3,
        )).called(1);
  });

  test('devuelve el fallo del repositorio sin cambiarlo', () async {
    const failure = Failure.server(FailureCode.networkConnectionFailed);
    when(() => repository.createCardPayment(
          orderId: 'o1',
          token: 'tok',
          paymentMethodId: 'visa',
          paymentTypeId: 'credit_card',
          installments: 3,
        )).thenReturn(TaskEither.left(failure));

    final result = await run();

    result.fold(
      (value) => expect(value, failure),
      (_) => fail('Debía fallar'),
    );
  });
}
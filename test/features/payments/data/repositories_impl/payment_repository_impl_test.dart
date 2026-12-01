import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/features/payments/data/datasources/payment_remote_data_source.dart';
import 'package:fruti_express_jahr_admin/features/payments/data/repositories_impl/payment_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../helpers/failure_helpers.dart';

class MockPaymentRemoteDataSource extends Mock
    implements PaymentRemoteDataSource {}

void main() {
  late MockPaymentRemoteDataSource remote;
  late PaymentRepositoryImpl repository;

  setUp(() {
    remote = MockPaymentRemoteDataSource();
    repository = PaymentRepositoryImpl(remote);
  });

  group('verifyPayment', () {
    test('devuelve el estado que responde el servidor', () async {
      when(() => remote.verifyPayment(orderId: 'o1'))
          .thenAnswer((_) async => 'approved');

      final result = await repository.verifyPayment(orderId: 'o1').run();

      result.fold(
        (failure) => fail('No debía fallar: $failure'),
        (status) => expect(status, 'approved'),
      );
      verify(() => remote.verifyPayment(orderId: 'o1')).called(1);
    });

    test('un error de permisos de la base se convierte en accessDenied', () async {
      when(() => remote.verifyPayment(orderId: 'o1')).thenThrow(
        PostgrestException(message: 'rls', code: '42501'),
      );

      final result = await repository.verifyPayment(orderId: 'o1').run();

      result.fold(
        (failure) => expect(codeOf(failure), FailureCode.accessDenied),
        (_) => fail('Debía fallar'),
      );
    });

    test('una excepción cualquiera se convierte en error genérico', () async {
      when(() => remote.verifyPayment(orderId: 'o1'))
          .thenThrow(Exception('No se pudo verificar el pago.'));

      final result = await repository.verifyPayment(orderId: 'o1').run();

      result.fold(
        (failure) => expect(codeOf(failure), FailureCode.genericError),
        (_) => fail('Debía fallar'),
      );
    });
  });

  group('cancelUnpaidOrder', () {
    test('termina bien si el servidor cancela el pedido', () async {
      when(() => remote.cancelUnpaidOrder(orderId: 'o1'))
          .thenAnswer((_) async {});

      final result = await repository.cancelUnpaidOrder(orderId: 'o1').run();

      expect(result.isRight(), isTrue);
    });

    test('devuelve un fallo si la base rechaza la cancelación', () async {
      when(() => remote.cancelUnpaidOrder(orderId: 'o1')).thenThrow(
        PostgrestException(message: 'Pedido no encontrado', code: 'P0001'),
      );

      final result = await repository.cancelUnpaidOrder(orderId: 'o1').run();

      result.fold(
        (failure) => expect(codeOf(failure), FailureCode.orderNotFound),
        (_) => fail('Debía fallar'),
      );
    });
  });
}
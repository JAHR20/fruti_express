import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/features/coupons/data/datasources/coupon_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/coupons/data/models/coupon_model.dart';
import 'package:fruti_express_jahr_admin/features/coupons/data/repositories_impl/coupon_repository_impl.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../helpers/failure_helpers.dart';
import '../../../../helpers/fakes.dart';

class MockCouponRemoteDataSource extends Mock
    implements CouponRemoteDataSource {}

void main() {
  late MockCouponRemoteDataSource remote;
  late CouponRepositoryImpl repository;

  final coupon = buildCoupon();
  final model = CouponModel.fromEntity(coupon);

  setUpAll(() => registerFallbackValue(model));

  setUp(() {
    remote = MockCouponRemoteDataSource();
    repository = CouponRepositoryImpl(remote);
  });

  group('getCouponByCode', () {
    test('un código que no existe devuelve null, no un error', () async {
      when(() => remote.getByCode('X')).thenAnswer((_) async => null);

      final result = await repository.getCouponByCode('X').run();

      result.fold(
        (failure) => fail('No debía fallar: $failure'),
        (value) => expect(value, isNull),
      );
    });

    test('un cupón existente se devuelve como entidad', () async {
      when(() => remote.getByCode('PROMO10')).thenAnswer((_) async => model);

      final result = await repository.getCouponByCode('PROMO10').run();

      result.fold(
        (failure) => fail('No debía fallar: $failure'),
        (value) => expect(value, coupon),
      );
    });

    test('un corte de red se convierte en fallo', () async {
      when(() => remote.getByCode('PROMO10'))
          .thenThrow(Exception('SocketException: sin red'));

      final result = await repository.getCouponByCode('PROMO10').run();

      result.fold(
        (failure) =>
            expect(codeOf(failure), FailureCode.networkConnectionFailed),
        (_) => fail('Debía fallar'),
      );
    });
  });

  group('getCoupons', () {
    test('pasa la opción de incluir inactivos', () async {
      when(() => remote.getAll(includeInactive: true))
          .thenAnswer((_) async => [model, model]);

      final result = await repository.getCoupons(includeInactive: true).run();

      result.fold(
        (failure) => fail('No debía fallar: $failure'),
        (list) => expect(list, hasLength(2)),
      );
      verify(() => remote.getAll(includeInactive: true)).called(1);
    });

    test('por defecto no incluye inactivos', () async {
      when(() => remote.getAll(includeInactive: false))
          .thenAnswer((_) async => []);

      await repository.getCoupons().run();

      verify(() => remote.getAll(includeInactive: false)).called(1);
    });
  });

  group('createCoupon y updateCoupon', () {
    test('crear devuelve el cupón creado', () async {
      when(() => remote.create(any())).thenAnswer((_) async => model);

      final result = await repository.createCoupon(coupon).run();

      result.fold(
        (failure) => fail('No debía fallar: $failure'),
        (created) => expect(created, coupon),
      );
    });

    test('crear con un código repetido es "el registro ya existe"', () async {
      when(() => remote.create(any())).thenThrow(
        PostgrestException(message: 'duplicate key', code: '23505'),
      );

      final result = await repository.createCoupon(coupon).run();

      result.fold(
        (failure) => expect(codeOf(failure), FailureCode.databaseRecordExists),
        (_) => fail('Debía fallar'),
      );
    });

    test('actualizar devuelve el cupón actualizado', () async {
      when(() => remote.update(any())).thenAnswer((_) async => model);

      final result = await repository.updateCoupon(coupon).run();

      result.fold(
        (failure) => fail('No debía fallar: $failure'),
        (updated) => expect(updated, coupon),
      );
    });
  });

  group('changeStatus', () {
    test('activar o desactivar termina bien', () async {
      when(() => remote.changeStatus('c1', false)).thenAnswer((_) async {});

      final result = await repository.changeStatus('c1', false).run();

      expect(result.isRight(), isTrue);
      verify(() => remote.changeStatus('c1', false)).called(1);
    });

    test('si falla el servidor, devuelve un fallo', () async {
      when(() => remote.changeStatus('c1', true))
          .thenThrow(PostgrestException(message: 'rls', code: '42501'));

      final result = await repository.changeStatus('c1', true).run();

      result.fold(
        (failure) => expect(codeOf(failure), FailureCode.accessDenied),
        (_) => fail('Debía fallar'),
      );
    });
  });
}
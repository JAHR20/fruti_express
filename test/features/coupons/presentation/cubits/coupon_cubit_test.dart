import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/use_cases/change_coupon_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/use_cases/create_coupon_use_case.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/use_cases/get_coupons_use_case.dart';
import 'package:fruti_express_jahr_admin/features/coupons/domain/use_cases/update_coupon_use_case.dart';
import 'package:fruti_express_jahr_admin/features/coupons/presentation/cubits/coupon_cubit.dart';
import 'package:fruti_express_jahr_admin/features/coupons/presentation/cubits/coupon_state.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';

class MockGetCoupons extends Mock implements GetCouponsUseCase {}

class MockCreateCoupon extends Mock implements CreateCouponUseCase {}

class MockUpdateCoupon extends Mock implements UpdateCouponUseCase {}

class MockChangeCouponStatus extends Mock
    implements ChangeCouponStatusUseCase {}

class MockAppUser extends Mock implements AppUser {}

void main() {
  late MockGetCoupons getCoupons;
  late MockCreateCoupon createCoupon;
  late MockUpdateCoupon updateCoupon;
  late MockChangeCouponStatus changeStatus;
  late AppUser admin;
  late CouponCubit cubit;

  final coupon = buildCoupon();
  const offline = Failure.server(FailureCode.networkConnectionFailed);
  const offlineMessage = 'No hay conexión a internet. Revisa tu red.';

  setUp(() {
    getCoupons = MockGetCoupons();
    createCoupon = MockCreateCoupon();
    updateCoupon = MockUpdateCoupon();
    changeStatus = MockChangeCouponStatus();
    admin = MockAppUser();

    cubit = CouponCubit(
      getCouponsUseCase: getCoupons,
      createCouponUseCase: createCoupon,
      updateCouponUseCase: updateCoupon,
      changeCouponStatusUseCase: changeStatus,
    );
  });

  tearDown(() => cubit.close());

  Future<void> flush() => Future<void>.delayed(Duration.zero);

  void stubList(List coupons) {
    when(
      () => getCoupons.execute(requester: admin, includeInactive: true),
    ).thenReturn(TaskEither.right(List.of(coupons.cast())));
  }

  void verifyReloaded(int times) => verify(
    () => getCoupons.execute(requester: admin, includeInactive: true),
  ).called(times);

  group('loadCoupons', () {
    test('carga todos los cupones, también los inactivos', () async {
      stubList([coupon]);

      await cubit.loadCoupons(admin);

      expect(cubit.state.coupons, [coupon]);
      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.errorMessage, isNull);
      verifyReloaded(1);
    });

    test('un fallo deja el mensaje y apaga el cargando', () async {
      when(
        () => getCoupons.execute(requester: admin, includeInactive: true),
      ).thenReturn(TaskEither.left(offline));

      await cubit.loadCoupons(admin);

      expect(cubit.state.isLoading, isFalse);
      expect(cubit.state.errorMessage, offlineMessage);
      expect(cubit.state.coupons, isEmpty);
    });
  });

  group('createCoupon', () {
    test('si sale bien, marca éxito y recarga la lista', () async {
      when(
        () => createCoupon.execute(currentUser: admin, coupon: coupon),
      ).thenReturn(TaskEither.right(coupon));
      stubList([coupon]);

      await cubit.createCoupon(currentUser: admin, coupon: coupon);
      await flush(); // la recarga se lanza sin esperarla

      expect(cubit.state.isSavingOperation, isFalse);
      expect(cubit.state.operationSuccessful, isTrue);
      expect(cubit.state.coupons, [coupon]);
      verifyReloaded(1);
    });

    test('si falla, deja el mensaje y no recarga', () async {
      when(
        () => createCoupon.execute(currentUser: admin, coupon: coupon),
      ).thenReturn(TaskEither.left(offline));

      await cubit.createCoupon(currentUser: admin, coupon: coupon);
      await flush();

      expect(cubit.state.isSavingOperation, isFalse);
      expect(cubit.state.operationError, offlineMessage);
      expect(cubit.state.operationSuccessful, isFalse);
      verifyNever(
        () => getCoupons.execute(requester: admin, includeInactive: true),
      );
    });

    test('un código repetido muestra que ya existe', () async {
      when(
        () => createCoupon.execute(currentUser: admin, coupon: coupon),
      ).thenReturn(
        TaskEither.left(
          const Failure.alreadyExists(FailureCode.databaseRecordExists),
        ),
      );

      await cubit.createCoupon(currentUser: admin, coupon: coupon);

      expect(
        cubit.state.operationError,
        'El registro ya existe en la base de datos.',
      );
    });

    test(
      'al empezar limpia el error y el éxito de la operación anterior',
      () async {
        when(
          () => createCoupon.execute(currentUser: admin, coupon: coupon),
        ).thenReturn(TaskEither.left(offline));
        await cubit.createCoupon(currentUser: admin, coupon: coupon);
        expect(cubit.state.operationError, isNotNull);

        when(
          () => createCoupon.execute(currentUser: admin, coupon: coupon),
        ).thenReturn(TaskEither.right(coupon));
        stubList([coupon]);
        await cubit.createCoupon(currentUser: admin, coupon: coupon);
        await flush();

        expect(cubit.state.operationError, isNull);
        expect(cubit.state.operationSuccessful, isTrue);
      },
    );
  });

  group('updateCoupon', () {
    test('si sale bien, libera el cupón, marca éxito y recarga', () async {
      when(
        () => updateCoupon.execute(currentUser: admin, couponToEdit: coupon),
      ).thenReturn(TaskEither.right(coupon));
      stubList([coupon]);

      await cubit.updateCoupon(currentUser: admin, coupon: coupon);
      await flush();

      expect(cubit.state.processingCouponId, isNull);
      expect(cubit.state.operationSuccessful, isTrue);
      verifyReloaded(1);
    });

    test('si falla, libera el cupón y deja el mensaje', () async {
      when(
        () => updateCoupon.execute(currentUser: admin, couponToEdit: coupon),
      ).thenReturn(TaskEither.left(offline));

      await cubit.updateCoupon(currentUser: admin, coupon: coupon);

      expect(cubit.state.processingCouponId, isNull);
      expect(cubit.state.operationError, offlineMessage);
    });
  });

  group('changeCouponStatus', () {
    test('desactivar manda el id y el nuevo estado, y recarga', () async {
      when(
        () => changeStatus.execute(
          currentUser: admin,
          couponId: 'c1',
          newState: false,
        ),
      ).thenReturn(TaskEither.right(unit));
      stubList([coupon]);

      await cubit.changeCouponStatus(
        currentUser: admin,
        couponId: 'c1',
        newState: false,
      );
      await flush();

      expect(cubit.state.processingCouponId, isNull);
      expect(cubit.state.operationSuccessful, isTrue);
      verify(
        () => changeStatus.execute(
          currentUser: admin,
          couponId: 'c1',
          newState: false,
        ),
      ).called(1);
      verifyReloaded(1);
    });

    test('si falla, libera el cupón y deja el mensaje', () async {
      when(
        () => changeStatus.execute(
          currentUser: admin,
          couponId: 'c1',
          newState: true,
        ),
      ).thenReturn(TaskEither.left(offline));

      await cubit.changeCouponStatus(
        currentUser: admin,
        couponId: 'c1',
        newState: true,
      );

      expect(cubit.state.processingCouponId, isNull);
      expect(cubit.state.operationError, offlineMessage);
    });
  });

  group('búsqueda y filtros', () {
    test('search guarda el texto', () {
      cubit.search('verano');

      expect(cubit.state.searchQuery, 'verano');
    });

    test('changeTab cambia la pestaña', () {
      cubit.changeTab(CouponsTab.inactive);

      expect(cubit.state.tab, CouponsTab.inactive);
    });

    test('empieza en la pestaña de todos y sin búsqueda', () {
      expect(cubit.state.tab, CouponsTab.all);
      expect(cubit.state.searchQuery, isEmpty);
    });
  });
}

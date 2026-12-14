import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/entities/promo_banner.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/change_promo_banner_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/create_promo_banner_use_case.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/delete_promo_banner_use_case.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/get_active_promo_banners_use_case.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/get_all_promo_banners_use_case.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/update_promo_banner_use_case.dart';
import 'package:fruti_express_jahr_admin/features/banners/presentation/cubits/promo_banner_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockPromoBannerRepository repository;
  late PromoBannerCubit cubit;
  final admin = buildUserWithRole(UserRole.admin);
  final banner = buildPromoBanner();
  const failure = Failure.server(FailureCode.genericError);

  setUpAll(() {
    registerFallbackValue(buildPromoBanner());
    registerFallbackValue(File('x.jpg'));
  });

  setUp(() {
    repository = MockPromoBannerRepository();
    cubit = PromoBannerCubit(
      getActivePromoBannersUseCase: GetActivePromoBannersUseCase(repository),
      getAllPromoBannersUseCase: GetAllPromoBannersUseCase(repository),
      createPromoBannerUseCase: CreatePromoBannerUseCase(repository),
      updatePromoBannerUseCase: UpdatePromoBannerUseCase(repository),
      changePromoBannerStatusUseCase: ChangePromoBannerStatusUseCase(
        repository,
      ),
      deleteBanner: DeletePromoBannerUseCase(repository),
    );
    when(repository.getActiveBanners).thenReturn(TaskEither.right([banner]));
    when(repository.getAllBanners).thenReturn(TaskEither.right([banner]));
  });

  tearDown(() => cubit.close());

  group('cargas', () {
    test('carga los banners activos', () async {
      await cubit.loadActiveBanners();

      expect(cubit.state.banners, [banner]);
      expect(cubit.state.isLoading, isFalse);
    });

    test('muestra el error de la carga', () async {
      when(repository.getActiveBanners).thenReturn(TaskEither.left(failure));

      await cubit.loadActiveBanners();

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.isLoading, isFalse);
    });

    test('el admin carga todos los banners', () async {
      await cubit.loadAllBanners(currentUser: admin);

      expect(cubit.state.banners, [banner]);
    });

    test('el cliente no puede cargar todos', () async {
      await cubit.loadAllBanners(
        currentUser: buildUserWithRole(UserRole.customer),
      );

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.banners, isEmpty);
    });

    test('una respuesta atrasada no pisa la carga nueva', () async {
      final slow = Completer<Either<Failure, List<PromoBanner>>>();
      final other = buildPromoBanner().copyWith(id: 'pb2');
      when(repository.getActiveBanners)
          .thenReturn(TaskEither(() => slow.future));
      when(repository.getAllBanners).thenReturn(TaskEither.right([other]));

      final first = cubit.loadActiveBanners();
      await cubit.loadAllBanners(currentUser: admin);
      slow.complete(right([banner]));
      await first;

      expect(cubit.state.banners, [other]);
    });
  });

  group('crear', () {
    test('crea el banner y recarga la lista antes de regresar', () async {
      when(() => repository.create(any()))
          .thenReturn(TaskEither.right(banner));

      await cubit.createBanner(currentUser: admin, banner: banner);

      expect(cubit.state.isOperationSuccessful, isTrue);
      expect(cubit.state.processingBannerId, isNull);
      expect(cubit.state.banners, [banner]);
      verify(repository.getAllBanners).called(1);
    });

    test('muestra el error y no recarga', () async {
      when(() => repository.create(any())).thenReturn(TaskEither.left(failure));

      await cubit.createBanner(currentUser: admin, banner: banner);

      expect(cubit.state.operationError, isNotNull);
      expect(cubit.state.isOperationSuccessful, isFalse);
      expect(cubit.state.processingBannerId, isNull);
      verifyNever(repository.getAllBanners);
    });

    test('un doble toque crea una sola vez', () async {
      final response = Completer<Either<Failure, PromoBanner>>();
      when(() => repository.create(any()))
          .thenReturn(TaskEither(() => response.future));

      final firstTap = cubit.createBanner(currentUser: admin, banner: banner);
      final secondTap = cubit.createBanner(currentUser: admin, banner: banner);
      response.complete(right(banner));
      await Future.wait([firstTap, secondTap]);

      verify(() => repository.create(any())).called(1);
    });
  });

  group('editar', () {
    test('reemplaza el banner editado en la lista', () async {
      final edited = banner.copyWith(title: 'Nuevo título');
      when(() => repository.update(any()))
          .thenReturn(TaskEither.right(edited));
      await cubit.loadAllBanners(currentUser: admin);

      await cubit.updateBanner(currentUser: admin, banner: edited);

      expect(cubit.state.banners, [edited]);
      expect(cubit.state.isOperationSuccessful, isTrue);
      expect(cubit.state.processingBannerId, isNull);
    });

    test('conserva la lista si falla', () async {
      when(() => repository.update(any())).thenReturn(TaskEither.left(failure));
      await cubit.loadAllBanners(currentUser: admin);

      await cubit.updateBanner(currentUser: admin, banner: banner);

      expect(cubit.state.banners, [banner]);
      expect(cubit.state.operationError, isNotNull);
      expect(cubit.state.processingBannerId, isNull);
    });
  });

  group('cambiar estado', () {
    test('actualiza el estado del banner en la lista', () async {
      when(() => repository.changeStatus('pb1', false))
          .thenReturn(TaskEither.right(unit));
      await cubit.loadAllBanners(currentUser: admin);

      await cubit.changeBannerStatus(
        currentUser: admin,
        id: 'pb1',
        isActive: false,
      );

      expect(cubit.state.banners.single.isActive, isFalse);
      expect(cubit.state.processingBannerId, isNull);
    });

    test('un doble toque cambia el estado una sola vez', () async {
      final response = Completer<Either<Failure, Unit>>();
      when(() => repository.changeStatus('pb1', false))
          .thenReturn(TaskEither(() => response.future));
      await cubit.loadAllBanners(currentUser: admin);

      final firstTap = cubit.changeBannerStatus(
        currentUser: admin,
        id: 'pb1',
        isActive: false,
      );
      final secondTap = cubit.changeBannerStatus(
        currentUser: admin,
        id: 'pb1',
        isActive: false,
      );
      response.complete(right(unit));
      await Future.wait([firstTap, secondTap]);

      verify(() => repository.changeStatus('pb1', false)).called(1);
    });
  });

  group('borrar', () {
    test('el admin quita el banner de la lista', () async {
      when(() => repository.delete('pb1')).thenReturn(TaskEither.right(unit));
      await cubit.loadAllBanners(currentUser: admin);

      await cubit.deleteBanner(currentUser: admin, id: 'pb1');

      expect(cubit.state.banners, isEmpty);
      expect(cubit.state.isOperationSuccessful, isTrue);
    });

    test('un encargado no puede borrar y la lista se conserva', () async {
      await cubit.loadAllBanners(currentUser: admin);

      await cubit.deleteBanner(
        currentUser: buildUserWithRole(UserRole.manager),
        id: 'pb1',
      );

      expect(cubit.state.banners, [banner]);
      expect(cubit.state.operationError, isNotNull);
      verifyNever(() => repository.delete(any()));
    });
  });

  test('clearOperationResult limpia el resultado de la operación', () async {
    when(() => repository.create(any())).thenReturn(TaskEither.left(failure));
    await cubit.createBanner(currentUser: admin, banner: banner);

    cubit.clearOperationResult();

    expect(cubit.state.operationError, isNull);
    expect(cubit.state.isOperationSuccessful, isFalse);
  });
}
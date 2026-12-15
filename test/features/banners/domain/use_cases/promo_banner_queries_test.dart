import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/get_active_promo_banners_use_case.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/get_all_promo_banners_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockPromoBannerRepository repository;
  final banners = [buildPromoBanner()];

  setUp(() => repository = MockPromoBannerRepository());

  test('los activos los puede pedir cualquiera', () async {
    when(repository.getActiveBanners).thenReturn(TaskEither.right(banners));

    final result = await GetActivePromoBannersUseCase(repository)
        .execute()
        .run();

    expect(result.toNullable(), banners);
  });

  test('el admin pide todos los banners', () async {
    when(repository.getAllBanners).thenReturn(TaskEither.right(banners));

    final result = await GetAllPromoBannersUseCase(repository)
        .execute(currentUser: buildUserWithRole(UserRole.admin))
        .run();

    expect(result.toNullable(), banners);
  });

  test('quien no es admin no puede pedir todos', () async {
    for (final role in [UserRole.manager, UserRole.customer, UserRole.deliveryPerson]) {
      final result = await GetAllPromoBannersUseCase(repository)
          .execute(currentUser: buildUserWithRole(role))
          .run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.permissionDenied),
        reason: '$role',
      );
    }
    verifyNever(repository.getAllBanners);
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/change_promo_banner_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockPromoBannerRepository repository;
  late ChangePromoBannerStatusUseCase useCase;

  setUp(() {
    repository = MockPromoBannerRepository();
    useCase = ChangePromoBannerStatusUseCase(repository);
  });

  test('el admin activa o desactiva un banner', () async {
    when(() => repository.changeStatus('pb1', false))
        .thenReturn(TaskEither.right(unit));

    final result = await useCase
        .execute(
          currentUser: buildUserWithRole(UserRole.admin),
          id: 'pb1',
          isActive: false,
        )
        .run();

    expect(result, right(unit));
  });

  test('rechaza a quien no es admin', () async {
    for (final role in [UserRole.manager, UserRole.customer, UserRole.deliveryPerson]) {
      final result = await useCase
          .execute(
            currentUser: buildUserWithRole(role),
            id: 'pb1',
            isActive: false,
          )
          .run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.permissionDenied),
        reason: '$role',
      );
    }
    verifyZeroInteractions(repository);
  });
}
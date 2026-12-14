import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/delete_promo_banner_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockPromoBannerRepository repository;
  late DeletePromoBannerUseCase useCase;

  setUp(() {
    repository = MockPromoBannerRepository();
    useCase = DeletePromoBannerUseCase(repository);
  });

  test('el admin borra un banner', () async {
    when(() => repository.delete('pb1')).thenReturn(TaskEither.right(unit));

    final result = await useCase
        .execute(currentUser: buildUserWithRole(UserRole.admin), id: 'pb1')
        .run();

    expect(result, right(unit));
  });

  test('solo el admin puede borrar', () async {
    for (final role in [
      UserRole.manager,
      UserRole.deliveryPerson,
      UserRole.customer,
    ]) {
      final result = await useCase
          .execute(currentUser: buildUserWithRole(role), id: 'pb1')
          .run();

      expect(
        result.getLeft().toNullable(),
        const Failure.unauthorized(FailureCode.adminRoleRequired),
        reason: '$role',
      );
    }
    verifyZeroInteractions(repository);
  });
}
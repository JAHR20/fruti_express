import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/entities/promo_banner.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/update_promo_banner_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockPromoBannerRepository repository;
  late UpdatePromoBannerUseCase useCase;
  final admin = buildUserWithRole(UserRole.admin);
  final banner = buildPromoBanner(imageUrl: 'actual');
  final file = File('foto.jpg');

  setUpAll(() {
    registerFallbackValue(buildPromoBanner());
    registerFallbackValue(File('x.jpg'));
  });

  setUp(() {
    repository = MockPromoBannerRepository();
    useCase = UpdatePromoBannerUseCase(repository);
    when(() => repository.update(any())).thenReturn(TaskEither.right(banner));
  });

  test('actualiza el banner conservando su imagen', () async {
    final result = await useCase
        .execute(currentUser: admin, banner: banner)
        .run();

    expect(result.toNullable(), banner);
    verify(() => repository.update(banner)).called(1);
    verifyNever(() => repository.uploadImage(any(), any()));
  });

  test('sube la imagen nueva y la guarda en el banner', () async {
    when(
      () => repository.uploadImage(file, any()),
    ).thenReturn(TaskEither.right('nueva-url'));

    await useCase
        .execute(currentUser: admin, banner: banner, imageFile: file)
        .run();

    final sent =
        verify(() => repository.update(captureAny())).captured.single
            as PromoBanner;
    expect(sent.imageUrl, 'nueva-url');
  });

  test('no actualiza si falla la subida de la imagen', () async {
    when(() => repository.uploadImage(file, any())).thenReturn(
      TaskEither.left(const Failure.server(FailureCode.genericError)),
    );

    final result = await useCase
        .execute(currentUser: admin, banner: banner, imageFile: file)
        .run();

    expect(result.isLeft(), isTrue);
    verifyNever(() => repository.update(any()));
  });

  test('rechaza a quien no es admin', () async {
    for (final role in [UserRole.manager, UserRole.customer, UserRole.deliveryPerson]) {
      final result = await useCase
          .execute(currentUser: buildUserWithRole(role), banner: banner)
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

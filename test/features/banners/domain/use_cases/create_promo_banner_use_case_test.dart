import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/entities/promo_banner.dart';
import 'package:fruti_express_jahr_admin/features/banners/domain/use_cases/create_promo_banner_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockPromoBannerRepository repository;
  late CreatePromoBannerUseCase useCase;
  final admin = buildUserWithRole(UserRole.admin);
  final banner = buildPromoBanner(imageUrl: 'actual');
  final file = File('foto.jpg');

  setUpAll(() {
  registerFallbackValue(buildPromoBanner());
  registerFallbackValue(File('x.jpg'));
});

  setUp(() {
    repository = MockPromoBannerRepository();
    useCase = CreatePromoBannerUseCase(repository);
    when(() => repository.create(any()))
        .thenReturn(TaskEither.right(banner));
  });

  test('crea el banner con la imagen que ya traía', () async {
    final result = await useCase
        .execute(currentUser: admin, banner: banner)
        .run();

    expect(result.toNullable(), banner);
    verify(() => repository.create(banner)).called(1);
    verifyNever(() => repository.uploadImage(any(), any()));
  });

  test('sube la imagen nueva y la guarda en el banner', () async {
    when(() => repository.uploadImage(file, any()))
        .thenReturn(TaskEither.right('nueva-url'));

    await useCase.execute(currentUser: admin, banner: banner, imageFile: file).run();

    final name =
        verify(() => repository.uploadImage(file, captureAny())).captured.single
            as String;
    expect(name, matches(RegExp(r'^banner_\d+\.jpg$')));
    final sent =
        verify(() => repository.create(captureAny())).captured.single
            as PromoBanner;
    expect(sent.imageUrl, 'nueva-url');
  });

  test('no crea el banner si falla la subida de la imagen', () async {
    when(() => repository.uploadImage(file, any())).thenReturn(
      TaskEither.left(const Failure.server(FailureCode.genericError)),
    );

    final result = await useCase
        .execute(currentUser: admin, banner: banner, imageFile: file)
        .run();

    expect(result.isLeft(), isTrue);
    verifyNever(() => repository.create(any()));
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
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/banners/data/models/promo_banner_model.dart';
import 'package:fruti_express_jahr_admin/features/banners/data/repositories_impl/promo_banner_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockPromoBannerRemoteDataSource dataSource;
  late PromoBannerRepositoryImpl repository;
  final banner = buildPromoBanner();
  final model = PromoBannerModelX.fromDomain(banner);

  setUp(() {
    dataSource = MockPromoBannerRemoteDataSource();
    repository = PromoBannerRepositoryImpl(dataSource);
  });

  test('las listas devuelven entidades', () async {
    when(dataSource.getActiveBanners).thenAnswer((_) async => [model]);
    when(dataSource.getAllBanners).thenAnswer((_) async => [model]);

    expect(
      (await repository.getActiveBanners().run()).toNullable(),
      [banner],
    );
    expect((await repository.getAllBanners().run()).toNullable(), [banner]);
  });

  test('getById devuelve null si no existe', () async {
    when(() => dataSource.getById('pb1')).thenAnswer((_) async => null);

    final result = await repository.getById('pb1').run();

    expect(result.isRight(), isTrue);
    expect(result.toNullable(), isNull);
  });

  test('getById devuelve la entidad', () async {
    when(() => dataSource.getById('pb1')).thenAnswer((_) async => model);

    expect((await repository.getById('pb1').run()).toNullable(), banner);
  });

  test('create y update devuelven la entidad guardada', () async {
    when(() => dataSource.create(model)).thenAnswer((_) async => model);
    when(() => dataSource.update(model)).thenAnswer((_) async => model);

    expect((await repository.create(banner).run()).toNullable(), banner);
    expect((await repository.update(banner).run()).toNullable(), banner);
  });

  test('changeStatus y delete llaman al datasource', () async {
    when(() => dataSource.changeStatus('pb1', false))
        .thenAnswer((_) async {});
    when(() => dataSource.delete('pb1')).thenAnswer((_) async {});

    expect(
      await repository.changeStatus('pb1', false).run(),
      right(unit),
    );
    expect(await repository.delete('pb1').run(), right(unit));
  });

  test('uploadImage devuelve la URL', () async {
    final file = File('foto.jpg');
    when(() => dataSource.uploadImage(file, 'banner.jpg'))
        .thenAnswer((_) async => 'url');

    final result = await repository.uploadImage(file, 'banner.jpg').run();

    expect(result.toNullable(), 'url');
  });

  test('devuelve Left si el datasource falla', () async {
    when(dataSource.getAllBanners).thenThrow(Exception('sin red'));

    expect((await repository.getAllBanners().run()).isLeft(), isTrue);
  });
}
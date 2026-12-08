import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/models/covering_branch_model.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/models/shipping_config_model.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/models/shipping_rate_model.dart';
import 'package:fruti_express_jahr_admin/features/shipping/data/repositories_impl/shipping_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockShippingRemoteDataSource dataSource;
  late ShippingRepositoryImpl repository;
  final config = buildShippingConfig();
  final configModel = ShippingConfigModel.fromEntity(config);
  final rate = buildShippingRate();
  final rateModel = ShippingRateModel.fromEntity(rate);

  setUp(() {
    dataSource = MockShippingRemoteDataSource();
    repository = ShippingRepositoryImpl(dataSource);
  });

  test('getConfig devuelve la entidad', () async {
    when(() => dataSource.getConfig('b1'))
        .thenAnswer((_) async => configModel);

    final result = await repository.getConfig('b1').run();

    expect(result.toNullable(), config);
  });

  test('getConfig devuelve null si no hay configuración', () async {
    when(() => dataSource.getConfig('b1')).thenAnswer((_) async => null);

    final result = await repository.getConfig('b1').run();

    expect(result.isRight(), isTrue);
    expect(result.toNullable(), isNull);
  });

  test('getRates devuelve entidades', () async {
    when(() => dataSource.getRates('b1'))
        .thenAnswer((_) async => [rateModel]);

    final result = await repository.getRates('b1').run();

    expect(result.toNullable(), [rate]);
  });

  test('saveConfig manda el modelo', () async {
    when(() => dataSource.saveConfig(configModel)).thenAnswer((_) async {});

    final result = await repository.saveConfig(config).run();

    expect(result, right(unit));
  });

  test('saveRates manda los modelos', () async {
    when(() => dataSource.saveRates(branchId: 'b1', rates: [rateModel]))
        .thenAnswer((_) async {});

    final result =
        await repository.saveRates(branchId: 'b1', rates: [rate]).run();

    expect(result, right(unit));
  });

  test('devuelve las sucursales con envío configurado', () async {
    when(dataSource.getBranchesWithConfiguredShipping)
        .thenAnswer((_) async => {'b1'});

    final result = await repository.getBranchesWithConfiguredShipping().run();

    expect(result.toNullable(), {'b1'});
  });

  test('findCoveringBranches devuelve entidades', () async {
    const model = CoveringBranchModel(
      branchId: 'b1',
      distanceKm: 2,
      shippingCost: 2000,
    );
    when(
      () => dataSource.findCoveringBranches(
        latitude: 25,
        longitude: -100,
        zipCode: '64000',
      ),
    ).thenAnswer((_) async => [model]);

    final result = await repository
        .findCoveringBranches(latitude: 25, longitude: -100, zipCode: '64000')
        .run();

    expect(result.toNullable(), [model.toEntity()]);
  });

  test('devuelve Left si el datasource falla', () async {
    when(() => dataSource.getRates('b1')).thenThrow(Exception('sin red'));

    final result = await repository.getRates('b1').run();

    expect(result.isLeft(), isTrue);
  });
}
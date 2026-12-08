import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/shipping_rate.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/delete_and_merge_shipping_rate_use_case.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/edit_shipping_rate_use_case.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/get_shipping_config_use_case.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/get_shipping_rates_use_case.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/save_shipping_config_use_case.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/save_shipping_rates_use_case.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/split_shipping_rate_use_case.dart';
import 'package:fruti_express_jahr_admin/features/shipping/presentation/cubits/shipping_admin_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockShippingRepository repository;
  late ShippingAdminCubit cubit;
  final admin = buildUserWithRole(UserRole.admin);
  final config = buildShippingConfig();
  final rates = [
    buildShippingRate(),
    buildShippingRate(id: 'r2', minDistanceKm: 3, maxDistanceKm: 6),
  ];
  const failure = Failure.validation(FailureCode.invalidBranchId);

  setUpAll(() => registerFallbackValue(<ShippingRate>[]));

  setUp(() {
    repository = MockShippingRepository();
    cubit = ShippingAdminCubit(
      getConfigUseCase: GetShippingConfigUseCase(repository),
      getRatesUseCase: GetShippingRatesUseCase(repository),
      saveConfigUseCase: SaveShippingConfigUseCase(repository),
      saveRatesUseCase: SaveShippingRatesUseCase(repository),
      splitRateUseCase: const SplitShippingRateUseCase(),
      deleteAndMergeRateUseCase: const DeleteAndMergeShippingRateUseCase(),
      editRateUseCase: const EditShippingRateUseCase(),
    );
    when(() => repository.getConfig('b1')).thenReturn(TaskEither.right(config));
    when(() => repository.getRates('b1')).thenReturn(TaskEither.right(rates));
    when(
      () => repository.saveRates(
        branchId: 'b1',
        rates: any(named: 'rates'),
      ),
    ).thenReturn(TaskEither.right(unit));
  });

  tearDown(() => cubit.close());

  List<ShippingRate> savedRates() =>
      verify(
            () => repository.saveRates(
              branchId: 'b1',
              rates: captureAny(named: 'rates'),
            ),
          ).captured.single
          as List<ShippingRate>;

  test('loadData carga configuración y tarifas', () async {
    await cubit.loadData('b1');

    expect(cubit.state.config, config);
    expect(cubit.state.rates, rates);
    expect(cubit.state.tempRadiusKm, 6);
    expect(cubit.state.isLoading, isFalse);
  });

  test('loadData usa 10 km si no hay configuración', () async {
    when(() => repository.getConfig('b1')).thenReturn(TaskEither.right(null));

    await cubit.loadData('b1');

    expect(cubit.state.tempRadiusKm, 10);
  });

  test('loadData muestra el error de las tarifas', () async {
    when(() => repository.getRates('b1')).thenReturn(TaskEither.left(failure));

    await cubit.loadData('b1');

    expect(cubit.state.error, startsWith('Error Tarifas'));
    expect(cubit.state.isLoading, isFalse);
  });

  test('saveConfig guarda y avisa', () async {
    when(
      () => repository.saveConfig(config),
    ).thenReturn(TaskEither.right(unit));

    await cubit.saveConfig(currentUser: admin, config: config);

    expect(cubit.state.config, config);
    expect(cubit.state.successMessage, isNotNull);
  });

  test('saveRates recarga y avisa', () async {
    await cubit.loadData('b1');

    await cubit.saveRates(currentUser: admin, branchId: 'b1', rates: rates);

    expect(cubit.state.successMessage, isNotNull);
    verify(() => repository.getRates('b1')).called(2);
  });

  test('saveRates conserva la lista si falla', () async {
    await cubit.loadData('b1');
    when(
      () => repository.saveRates(
        branchId: 'b1',
        rates: any(named: 'rates'),
      ),
    ).thenReturn(TaskEither.left(failure));

    await cubit.saveRates(currentUser: admin, branchId: 'b1', rates: rates);

    expect(cubit.state.rates, rates);
    expect(cubit.state.error, isNotNull);
    expect(cubit.state.successMessage, isNull);
  });

  test('splitRate guarda las tarifas divididas', () async {
    await cubit.loadData('b1');

    await cubit.splitRate(
      currentUser: admin,
      branchId: 'b1',
      rateId: 'r1',
      name: 'Nueva',
      minKm: 1,
      maxKm: 2,
      costInCents: 2500,
    );

    expect(savedRates().length, 4);
  });

  test('splitRate no guarda un rango inválido', () async {
    await cubit.loadData('b1');

    await cubit.splitRate(
      currentUser: admin,
      branchId: 'b1',
      rateId: 'r1',
      name: 'Nueva',
      minKm: 2,
      maxKm: 4,
      costInCents: 2500,
    );

    expect(cubit.state.error, isNotNull);
    verifyNever(
      () => repository.saveRates(
        branchId: 'b1',
        rates: any(named: 'rates'),
      ),
    );
  });

  test('deleteAndMergeRate guarda el rango unido', () async {
    await cubit.loadData('b1');

    await cubit.deleteAndMergeRate(
      currentUser: admin,
      branchId: 'b1',
      rateId: 'r1',
    );

    expect(savedRates().single.minDistanceKm, 0);
  });

  test('editRate guarda el nuevo costo', () async {
    await cubit.loadData('b1');

    await cubit.editRate(
      currentUser: admin,
      branchId: 'b1',
      rateId: 'r1',
      name: 'Centro',
      minKm: 0,
      maxKm: 3,
      maxRadiusKm: 6,
      costInCents: 2500,
    );

    expect(savedRates().first.cost, 2500);
  });

  test('saveConfig recarga las tarifas', () async {
    when(
      () => repository.saveConfig(config),
    ).thenReturn(TaskEither.right(unit));

    await cubit.saveConfig(currentUser: admin, config: config);

    expect(cubit.state.rates, rates);
    verify(() => repository.getRates('b1')).called(1);
  });
}

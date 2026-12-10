import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/logging/app_logger.dart';
import 'package:fruti_express_jahr_admin/core/services/postali/postali_models.dart';
import 'package:fruti_express_jahr_admin/core/services/postali/postali_service.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/create_branch_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/get_coverage_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/get_location_by_postal_code_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/update_branch_coverage_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/update_branch_use_case.dart';
import 'package:fruti_express_jahr_admin/features/branches/presentation/cubits/wizard_branch_cubit.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/shipping_config.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/enums/shipping_strategy.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/get_shipping_config_use_case.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/save_shipping_config_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

class _MockPostaliService extends Mock implements PostaliService {}

class _MockLogger extends Mock implements AppLogger {}

void main() {
  late MockBranchRepository branches;
  late MockShippingRepository shipping;
  late _MockPostaliService postali;
  late _MockLogger logger;
  late WizardBranchCubit cubit;
  final admin = buildUserWithRole(UserRole.admin);
  final branch = buildBranch();
  const failure = Failure.validation(FailureCode.invalidBranchId);

  const postalInfo = PostaliPostalCode(
    postalCode: '64000',
    state: 'Nuevo León',
    stateSlug: 'nuevo-leon',
    municipality: 'Monterrey',
    municipalitySlug: 'monterrey',
    settlements: [],
  );
  const municipalityInfo = PostaliMunicipality(
    state: 'Nuevo León',
    stateSlug: 'nuevo-leon',
    municipality: 'Monterrey',
    municipalitySlug: 'monterrey',
    totalSettlements: 2,
    truncated: false,
    neighborhoods: [
      PostaliNeighborhood(postalCode: '64000', name: 'Centro', type: 'Colonia'),
      PostaliNeighborhood(
        postalCode: '64010',
        name: 'Obispado',
        type: 'Colonia',
      ),
    ],
  );

  setUpAll(() {
    registerFallbackValue(buildBranch());
    registerFallbackValue(buildShippingConfig());
  });

  setUp(() {
    branches = MockBranchRepository();
    shipping = MockShippingRepository();
    postali = _MockPostaliService();
    logger = _MockLogger();
    cubit = WizardBranchCubit(
      createBranchUseCase: CreateBranchUseCase(branches),
      updateBranchUseCase: UpdateBranchUseCase(branches),
      getLocationByPostalCodeUseCase: GetLocationByPostalCodeUseCase(postali),
      getCoverageUseCase: GetCoverageUseCase(branches),
      updateBranchCoverageUseCase: UpdateBranchCoverageUseCase(branches),
      getShippingConfigUseCase: GetShippingConfigUseCase(shipping),
      saveShippingConfigUseCase: SaveShippingConfigUseCase(shipping),
      logger: logger,
    );
    when(
      () => postali.fetchPostalCode('64000'),
    ).thenAnswer((_) async => postalInfo);
    when(
      () => postali.fetchMunicipality(
        stateSlug: 'nuevo-leon',
        municipalitySlug: 'monterrey',
      ),
    ).thenAnswer((_) async => municipalityInfo);
    when(() => branches.getByName(any())).thenReturn(TaskEither.right(null));
    when(() => branches.create(any())).thenReturn(TaskEither.right(branch));
    when(() => branches.getById('b1')).thenReturn(TaskEither.right(branch));
    when(() => branches.update(any())).thenReturn(TaskEither.right(branch));
    when(
      () => branches.getCoverage('b1'),
    ).thenReturn(TaskEither.right(['64000']));
    when(
      () => branches.updateCoverage(
        branchId: 'b1',
        postalCodes: any(named: 'postalCodes'),
      ),
    ).thenReturn(TaskEither.right(unit));
    when(
      () => shipping.getConfig('b1'),
    ).thenReturn(TaskEither.right(buildShippingConfig()));
    when(() => shipping.saveConfig(any())).thenReturn(TaskEither.right(unit));
  });

  tearDown(() => cubit.close());

  Future<void> fillStep1() async {
    await cubit.searchByPostalCode('64000');
    cubit.updateField(
      name: 'Centro',
      street: 'Juárez',
      exteriorNumber: '10',
      neighborhood: 'Centro',
      latitude: 25.68,
      longitude: -100.31,
    );
  }

  group('formulario', () {
    test('changeStep cambia de paso', () {
      cubit.changeStep(2);

      expect(cubit.state.currentStep, 2);
    });

    test('updateField conserva los demás campos', () {
      cubit.updateField(name: 'Centro');
      cubit.updateField(street: 'Juárez');

      expect(cubit.state.name, 'Centro');
      expect(cubit.state.street, 'Juárez');
    });

    test('updateShippingConfig parte de 10 km con Haversine', () {
      cubit.updateShippingConfig(requirePostalCodeValidation: true);

      final config = cubit.state.shippingConfig!;
      expect(config.maxRadiusKm, 10);
      expect(config.strategy, ShippingStrategy.haversine);
      expect(config.requireZipCodeValidation, isTrue);
    });

    test('togglePostalCode agrega y quita sin repetir', () {
      cubit.togglePostalCode('64000', true);
      cubit.togglePostalCode('64000', true);
      cubit.togglePostalCode('64010', true);
      cubit.togglePostalCode('64000', false);

      expect(cubit.state.selectedPostalCodes, ['64010']);
    });
  });

  group('searchByPostalCode', () {
    test('carga la ubicación y selecciona todos los códigos', () async {
      await cubit.searchByPostalCode('64000');

      expect(cubit.state.state, 'Nuevo León');
      expect(cubit.state.municipality, 'Monterrey');
      expect(cubit.state.availablePostalCodes, ['64000', '64010']);
      expect(cubit.state.selectedPostalCodes, ['64000', '64010']);
    });

    test('un código incompleto borra la ubicación anterior', () async {
      await cubit.searchByPostalCode('64000');

      await cubit.searchByPostalCode('6400');

      expect(cubit.state.municipality, isNull);
      expect(cubit.state.state, isNull);
      expect(cubit.state.availablePostalCodes, isEmpty);
      expect(cubit.state.selectedPostalCodes, isEmpty);
    });

    test('un código que no existe borra la ubicación y avisa', () async {
      await cubit.searchByPostalCode('64000');
      when(
        () => postali.fetchPostalCode('99999'),
      ).thenAnswer((_) async => null);

      await cubit.searchByPostalCode('99999');

      expect(cubit.state.municipality, isNull);
      expect(cubit.state.errorMessage, isNotNull);
    });

    test('una respuesta atrasada no pisa el código nuevo', () async {
      final slow = Completer<PostaliPostalCode?>();
      when(
        () => postali.fetchPostalCode('64000'),
      ).thenAnswer((_) => slow.future);

      final searching = cubit.searchByPostalCode('64000');
      await cubit.searchByPostalCode('6400');
      slow.complete(postalInfo);
      await searching;

      expect(cubit.state.municipality, isNull);
      expect(cubit.state.postalCode, '6400');
    });
  });

  group('saveStep1', () {
    test('pide un código postal válido antes de guardar', () async {
      await cubit.saveStep1(currentUser: admin);

      expect(cubit.state.errorMessage, isNotNull);
      verifyZeroInteractions(branches);
    });

    test('crea la sucursal', () async {
      await fillStep1();

      await cubit.saveStep1(currentUser: admin);

      expect(cubit.state.isStep1Completed, isTrue);
      expect(cubit.state.createdBranchId, 'b1');
      expect(cubit.state.isSaving, isFalse);
    });

    test('edita la sucursal con los datos del formulario', () async {
      await fillStep1();
      cubit.updateField(name: 'Norte');

      await cubit.saveStep1(currentUser: admin, branchToEdit: branch);

      final sent =
          verify(() => branches.update(captureAny())).captured.single as Branch;
      expect(sent.name, 'Norte');
      expect(sent.municipality, 'Monterrey');
      verifyNever(() => branches.create(any()));
    });

    test('muestra el error si no se puede guardar', () async {
      when(() => branches.create(any())).thenReturn(TaskEither.left(failure));
      await fillStep1();

      await cubit.saveStep1(currentUser: admin);

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.isStep1Completed, isFalse);
      expect(cubit.state.isSaving, isFalse);
    });

    test('un doble toque crea una sola vez', () async {
      final response = Completer<Either<Failure, Branch>>();
      when(
        () => branches.create(any()),
      ).thenReturn(TaskEither(() => response.future));
      await fillStep1();

      final firstTap = cubit.saveStep1(currentUser: admin);
      final secondTap = cubit.saveStep1(currentUser: admin);
      response.complete(right(branch));
      await Future.wait([firstTap, secondTap]);

      verify(() => branches.create(any())).called(1);
    });
  });

  group('initializeEdition', () {
    test('carga cobertura, configuración y ubicación', () async {
      await cubit.initializeEdition(branch, 2);

      expect(cubit.state.currentStep, 2);
      expect(cubit.state.createdBranchId, 'b1');
      expect(cubit.state.selectedPostalCodes, ['64000']);
      expect(cubit.state.availablePostalCodes, ['64000', '64010']);
      expect(cubit.state.shippingConfig, isNotNull);
      expect(cubit.state.isSearchingLocation, isFalse);
    });

    test('conserva los códigos guardados si falla la ubicación', () async {
      when(
        () => postali.fetchPostalCode('64000'),
      ).thenAnswer((_) async => null);

      await cubit.initializeEdition(branch, 2);

      expect(cubit.state.selectedPostalCodes, ['64000']);
      expect(cubit.state.isSearchingLocation, isFalse);
    });

    test('si falla la cobertura, no deja terminar el asistente', () async {
      when(
        () => branches.getCoverage('b1'),
      ).thenReturn(TaskEither.left(failure));

      await cubit.initializeEdition(branch, 2);
      await cubit.finishWizard(admin);

      expect(cubit.state.editionLoadFailed, isTrue);
      expect(cubit.state.isSaveSuccessful, isFalse);
      verifyNever(
        () => branches.updateCoverage(
          branchId: any(named: 'branchId'),
          postalCodes: any(named: 'postalCodes'),
        ),
      );
      verifyNever(() => shipping.saveConfig(any()));
    });

    test('si falla la configuración, no deja terminar el asistente', () async {
      when(() => shipping.getConfig('b1')).thenReturn(TaskEither.left(failure));

      await cubit.initializeEdition(branch, 2);
      await cubit.finishWizard(admin);

      expect(cubit.state.editionLoadFailed, isTrue);
      verifyNever(() => shipping.saveConfig(any()));
    });

    test('una sucursal sin configuración sí puede terminar', () async {
      when(() => shipping.getConfig('b1')).thenReturn(TaskEither.right(null));

      await cubit.initializeEdition(branch, 2);

      expect(cubit.state.editionLoadFailed, isFalse);
    });
  });

  group('finishWizard', () {
    test('sin sucursal creada avisa y lo registra', () async {
      await cubit.finishWizard(admin);

      expect(cubit.state.errorMessage, isNotNull);
      verify(() => logger.error(any())).called(1);
    });

    test('guarda la cobertura y la configuración', () async {
      await cubit.initializeEdition(branch, 2);
      cubit.togglePostalCode('64010', true);

      await cubit.finishWizard(admin);

      final config =
          verify(() => shipping.saveConfig(captureAny())).captured.single
              as ShippingConfig;
      expect(config.allowedZipCodes, ['64000', '64010']);
      expect(cubit.state.isSaveSuccessful, isTrue);
      expect(cubit.state.isSaving, isFalse);
    });

    test('si falla la cobertura no guarda la configuración', () async {
      when(
        () => branches.updateCoverage(
          branchId: 'b1',
          postalCodes: any(named: 'postalCodes'),
        ),
      ).thenReturn(TaskEither.left(failure));
      await cubit.initializeEdition(branch, 2);

      await cubit.finishWizard(admin);

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.isSaveSuccessful, isFalse);
      verifyNever(() => shipping.saveConfig(any()));
    });

    test('si falla la configuración no marca éxito', () async {
      when(
        () => shipping.saveConfig(any()),
      ).thenReturn(TaskEither.left(failure));
      await cubit.initializeEdition(branch, 2);

      await cubit.finishWizard(admin);

      expect(cubit.state.errorMessage, isNotNull);
      expect(cubit.state.isSaveSuccessful, isFalse);
    });
  });
}

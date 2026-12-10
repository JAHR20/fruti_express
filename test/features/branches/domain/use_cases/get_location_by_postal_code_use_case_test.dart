import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/services/postali/postali_models.dart';
import 'package:fruti_express_jahr_admin/core/services/postali/postali_service.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/get_location_by_postal_code_use_case.dart';
import 'package:mocktail/mocktail.dart';

class _MockPostaliService extends Mock implements PostaliService {}

void main() {
  late _MockPostaliService service;
  late GetLocationByPostalCodeUseCase useCase;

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
    totalSettlements: 3,
    truncated: false,
    neighborhoods: [
      PostaliNeighborhood(postalCode: '64010', name: 'Obispado', type: 'Colonia'),
      PostaliNeighborhood(postalCode: '64000', name: 'Centro', type: 'Colonia'),
      PostaliNeighborhood(postalCode: '64000', name: 'Zona Roja', type: 'Colonia'),
    ],
  );

  setUp(() {
    service = _MockPostaliService();
    useCase = GetLocationByPostalCodeUseCase(service);
    when(() => service.fetchPostalCode('64000'))
        .thenAnswer((_) async => postalInfo);
    when(
      () => service.fetchMunicipality(
        stateSlug: 'nuevo-leon',
        municipalitySlug: 'monterrey',
      ),
    ).thenAnswer((_) async => municipalityInfo);
  });

  test('arma la ubicación agrupando las colonias por código postal', () async {
    final result = (await useCase.execute(' 64000 ').run()).toNullable()!;

    expect(result.postalCode, '64000');
    expect(result.state, 'Nuevo León');
    expect(result.municipality, 'Monterrey');
    expect(result.availablePostalCodes, ['64000', '64010']);
    expect(result.neighborhoodsByPostalCode, {
      '64000': ['Centro', 'Zona Roja'],
      '64010': ['Obispado'],
    });
  });

  test('rechaza un código postal que no mide 5 caracteres', () async {
    for (final cp in ['', '1234', '123456']) {
      final result = await useCase.execute(cp).run();

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.invalidPostalCodeLength),
      );
    }
    verifyZeroInteractions(service);
  });

  test('falla si el código postal no existe', () async {
    when(() => service.fetchPostalCode('64000'))
        .thenAnswer((_) async => null);

    final result = await useCase.execute('64000').run();

    expect(
      result.getLeft().toNullable(),
      const Failure.notFound(FailureCode.postalCodeNotFound),
    );
    verifyNever(
      () => service.fetchMunicipality(
        stateSlug: any(named: 'stateSlug'),
        municipalitySlug: any(named: 'municipalitySlug'),
      ),
    );
  });

  test('falla si el servicio no responde al buscar el código postal', () async {
    when(() => service.fetchPostalCode('64000')).thenThrow(Exception('sin red'));

    final result = await useCase.execute('64000').run();

    expect(
      result.getLeft().toNullable(),
      const Failure.notFound(FailureCode.postalCodeNotFound),
    );
  });

  test('falla si no hay información del municipio', () async {
    when(
      () => service.fetchMunicipality(
        stateSlug: 'nuevo-leon',
        municipalitySlug: 'monterrey',
      ),
    ).thenAnswer((_) async => null);

    final result = await useCase.execute('64000').run();

    expect(
      result.getLeft().toNullable(),
      const Failure.notFound(FailureCode.municipalityInfoNotFound),
    );
  });
}
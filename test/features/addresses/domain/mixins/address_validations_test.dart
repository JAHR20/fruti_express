import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/entities/address.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/mixins/address_validations.dart';

class _Validator with AddressValidations {}

void main() {
  final validator = _Validator();
  final address = Address(
    id: 'a1',
    userId: 'u1',
    alias: 'Casa',
    street: 'Juárez',
    exteriorNumber: '10',
    neighborhood: 'Centro',
    zipCode: '64000',
    municipality: 'Monterrey',
    state: 'Nuevo León',
    createdAt: DateTime(2026),
    latitude: 25.68,
    longitude: -100.31,
  );

  group('validateId', () {
    test('acepta un id con texto', () async {
      final result = await validator
          .validateId('a1', FailureCode.invalidAddressData)
          .run();
      expect(result.isRight(), isTrue);
    });

    test('rechaza un id con solo espacios', () async {
      final result = await validator
          .validateId('  ', FailureCode.invalidAddressData)
          .run();
      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.invalidAddressData),
      );
    });
  });

  group('validateAddressData', () {
    test('acepta una dirección completa', () async {
      final result = await validator.validateAddressData(address).run();
      expect(result.isRight(), isTrue);
    });

    test('acepta coordenadas en el límite', () async {
      final result = await validator
          .validateAddressData(address.copyWith(latitude: 90, longitude: -180))
          .run();
      expect(result.isRight(), isTrue);
    });

    final incompletas = {
      'calle': address.copyWith(street: ' '),
      'número exterior': address.copyWith(exteriorNumber: ' '),
      'colonia': address.copyWith(neighborhood: ' '),
      'código postal': address.copyWith(zipCode: ' '),
      'municipio': address.copyWith(municipality: ' '),
      'estado': address.copyWith(state: ' '),
    };
    incompletas.forEach((campo, value) {
      test('rechaza si falta $campo', () async {
        final result = await validator.validateAddressData(value).run();
        expect(
          result.getLeft().toNullable(),
          const Failure.validation(FailureCode.invalidAddressData),
        );
      });
    });

    final fueraDeRango = {
      'latitud menor': address.copyWith(latitude: -90.1),
      'latitud mayor': address.copyWith(latitude: 90.1),
      'longitud menor': address.copyWith(longitude: -180.1),
      'longitud mayor': address.copyWith(longitude: 180.1),
    };
    fueraDeRango.forEach((caso, value) {
      test('rechaza $caso', () async {
        final result = await validator.validateAddressData(value).run();
        expect(
          result.getLeft().toNullable(),
          const Failure.validation(FailureCode.invalidCoordinates),
        );
      });
    });
  });
}

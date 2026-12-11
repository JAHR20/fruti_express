import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/user_profile.dart';

import '../../../../helpers/fakes.dart';

void main() {
  group('fullNameSnapshot', () {
    test('une nombre y los dos apellidos', () {
      final profile = buildUserProfile(maternalLastName: 'López');

      expect(profile.fullNameSnapshot, 'Ana Pérez López');
    });

    test('sin apellido materno no deja espacios de sobra', () {
      expect(buildUserProfile().fullNameSnapshot, 'Ana Pérez');
    });

    test('un apellido materno vacío tampoco deja espacios', () {
      final profile = buildUserProfile(maternalLastName: '');

      expect(profile.fullNameSnapshot, 'Ana Pérez');
    });
  });

  group('isComplete', () {
    test('es completo con nombre y apellido paterno', () {
      expect(buildUserProfile().isComplete, isTrue);
    });

    test('no es completo si falta el nombre o el apellido paterno', () {
      final noName = buildUserProfile().copyWith(firstName: ' ');
      final noLastName = buildUserProfile().copyWith(paternalLastName: '');

      expect(noName.isComplete, isFalse);
      expect(noLastName.isComplete, isFalse);
    });
  });
}
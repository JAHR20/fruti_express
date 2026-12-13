import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/users/data/models/app_user_model.dart';
import 'package:fruti_express_jahr_admin/features/users/data/models/user_profile_model.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final profileJson = <String, dynamic>{
    'id': 'u1',
    'first_name': 'Ana',
    'last_name': 'Pérez',
    'maternal_last_name': 'López',
    'alias': null,
    'phone': '5550000000',
    'avatar_url': null,
    'updated_at': null,
  };

  group('UserProfileModel', () {
    test('lee las columnas de la base de datos', () {
      final profile = UserProfileModel.fromJson(profileJson).toEntity();

      expect(profile.firstName, 'Ana');
      expect(profile.paternalLastName, 'Pérez');
      expect(profile.maternalLastName, 'López');
      expect(profile.phone, '5550000000');
    });

    test('un nombre o apellido nulo queda como texto vacío', () {
      final profile = UserProfileModel.fromJson({
        ...profileJson,
        'first_name': null,
        'last_name': null,
      }).toEntity();

      expect(profile.firstName, '');
      expect(profile.paternalLastName, '');
    });

    test('convierte de entidad a modelo y de regreso', () {
      final profile = buildUserProfile(maternalLastName: 'López');

      expect(UserProfileModel.fromDomain(profile).toEntity(), profile);
    });

    test('escribe el apellido paterno en la columna last_name', () {
      final json = UserProfileModel.fromDomain(buildUserProfile()).toJson();

      expect(json['last_name'], 'Pérez');
      expect(json['first_name'], 'Ana');
    });
  });

  group('AppUserModel', () {
    final userJson = <String, dynamic>{
      'id': 'u1',
      'email': 'u1@correo.com',
      'role': 'deliveryPerson',
      'is_active': true,
      'branch_id': 'b1',
      'created_at': '2026-01-01T00:00:00.000Z',
      'user_profiles': profileJson,
    };

    test('lee el usuario con su perfil', () {
      final user = AppUserModel.fromJson(userJson).toEntity();

      expect(user.id, 'u1');
      expect(user.email, 'u1@correo.com');
      expect(user.role, UserRole.deliveryPerson);
      expect(user.active, isTrue);
      expect(user.branchId, 'b1');
      expect(user.profile.firstName, 'Ana');
    });

    test('lee cada rol por su nombre', () {
      for (final role in UserRole.values) {
        final user = AppUserModel.fromJson({
          ...userJson,
          'role': role.name,
        }).toEntity();

        expect(user.role, role);
      }
    });

    test('la sucursal puede venir vacía', () {
      final user = AppUserModel.fromJson({
        ...userJson,
        'branch_id': null,
      }).toEntity();

      expect(user.branchId, isNull);
    });
  });
}
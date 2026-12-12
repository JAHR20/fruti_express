import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/users/data/models/app_user_model.dart';
import 'package:fruti_express_jahr_admin/features/users/data/models/user_profile_model.dart';
import 'package:fruti_express_jahr_admin/features/users/data/repositories_impl/user_repository_impl.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRemoteDatasource datasource;
  late UserRepositoryImpl repository;

  AppUserModel modelOf(String id, {String role = 'customer'}) =>
      AppUserModel.fromJson({
        'id': id,
        'email': '$id@correo.com',
        'role': role,
        'is_active': true,
        'branch_id': null,
        'created_at': '2026-01-01T00:00:00.000Z',
        'user_profiles': {'id': id, 'first_name': 'Ana', 'last_name': 'Pérez'},
      });

  setUp(() {
    datasource = MockUserRemoteDatasource();
    repository = UserRepositoryImpl(datasource);
  });

  test('las listas devuelven entidades', () async {
    when(datasource.getAll).thenAnswer((_) async => [modelOf('u1')]);
    when(() => datasource.searchUsers('ana'))
        .thenAnswer((_) async => [modelOf('u2')]);
    when(() => datasource.getDeliveryPersons(branchId: 'b1'))
        .thenAnswer((_) async => [modelOf('u3', role: 'deliveryPerson')]);
    when(() => datasource.getByBranch('b1'))
        .thenAnswer((_) async => [modelOf('u4')]);

    final all = await repository.getAll().run();
    final found = await repository.searchUsers('ana').run();
    final couriers = await repository.getDeliveryPersons(branchId: 'b1').run();
    final customers = await repository.getCustomersWhoBoughtInBranch('b1').run();

    expect(all.toNullable()!.single.id, 'u1');
    expect(found.toNullable()!.single.id, 'u2');
    expect(couriers.toNullable()!.single.role, UserRole.deliveryPerson);
    expect(customers.toNullable()!.single.id, 'u4');
  });

  test('getById devuelve la entidad', () async {
    when(() => datasource.getById('u1'))
        .thenAnswer((_) async => modelOf('u1'));

    final result = await repository.getById('u1').run();

    expect(result.toNullable()!.id, 'u1');
  });

  test('getById falla si no existe', () async {
    when(() => datasource.getById('u1')).thenAnswer((_) async => null);

    expect((await repository.getById('u1').run()).isLeft(), isTrue);
  });

  test('countActiveAdmins cuenta administradores activos', () async {
    when(
      () => datasource.countByRoleAndStatus(role: 'admin', active: true),
    ).thenAnswer((_) async => 2);

    final result = await repository.countActiveAdmins().run();

    expect(result.toNullable(), 2);
  });

  test('managerExistsInBranch devuelve la respuesta', () async {
    when(() => datasource.managerExistsInBranch('b1'))
        .thenAnswer((_) async => true);

    final result = await repository.managerExistsInBranch('b1').run();

    expect(result.toNullable(), isTrue);
  });

  test('update devuelve el perfil guardado', () async {
    final profile = buildUserProfile();
    final model = UserProfileModel.fromDomain(profile);
    when(() => datasource.updateProfile(model)).thenAnswer((_) async => model);

    final result = await repository.update(profile).run();

    expect(result.toNullable(), profile);
  });

  test('changeStatus devuelve el usuario actualizado', () async {
    when(() => datasource.changeStatus(id: 'u1', active: false))
        .thenAnswer((_) async => modelOf('u1'));

    final result = await repository.changeStatus(id: 'u1', active: false).run();

    expect(result.toNullable()!.id, 'u1');
  });

  test('changeRole manda el rol por su nombre', () async {
    when(
      () => datasource.changeRole(
        id: 'u1',
        role: 'deliveryPerson',
        branchId: 'b1',
      ),
    ).thenAnswer((_) async => modelOf('u1', role: 'deliveryPerson'));

    final result = await repository
        .changeRole(id: 'u1', newRole: UserRole.deliveryPerson, branchId: 'b1')
        .run();

    expect(result.toNullable()!.role, UserRole.deliveryPerson);
  });

  test('devuelve Left si el datasource falla', () async {
    when(datasource.getAll).thenThrow(Exception('sin red'));

    expect((await repository.getAll().run()).isLeft(), isTrue);
  });
}
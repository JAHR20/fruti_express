import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/addresses/data/models/address_model.dart';
import 'package:fruti_express_jahr_admin/features/addresses/data/repositories_impl/address_repository_impl.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockAddressRemoteDataSource dataSource;
  late AddressRepositoryImpl repository;
  final address = buildAddress();
  final model = AddressModelX.fromDomain(address);

  setUp(() {
    dataSource = MockAddressRemoteDataSource();
    repository = AddressRepositoryImpl(dataSource);
  });

  test('getByUser devuelve entidades', () async {
    when(() => dataSource.getByUser('u1')).thenAnswer((_) async => [model]);

    final result = await repository.getByUser('u1').run();

    expect(result.toNullable(), [address]);
  });

  test('create devuelve la dirección creada', () async {
    when(() => dataSource.create(model)).thenAnswer((_) async => model);

    final result = await repository.create(address).run();

    expect(result.toNullable(), address);
  });

  test('update devuelve la dirección actualizada', () async {
    when(() => dataSource.update(model)).thenAnswer((_) async => model);

    final result = await repository.update(address).run();

    expect(result.toNullable(), address);
  });

  test('delete llama al datasource', () async {
    when(() => dataSource.delete('a1')).thenAnswer((_) async {});

    final result = await repository.delete('a1').run();

    expect(result, right(unit));
    verify(() => dataSource.delete('a1')).called(1);
  });

  test('setAsMain llama al datasource', () async {
    when(() => dataSource.setAsMain('u1', 'a1')).thenAnswer((_) async {});

    final result =
        await repository.setAsMain(userId: 'u1', addressId: 'a1').run();

    expect(result, right(unit));
    verify(() => dataSource.setAsMain('u1', 'a1')).called(1);
  });

  test('devuelve Left si el datasource falla', () async {
    when(() => dataSource.getByUser('u1')).thenThrow(Exception('sin red'));

    final result = await repository.getByUser('u1').run();

    expect(result.isLeft(), isTrue);
  });
}
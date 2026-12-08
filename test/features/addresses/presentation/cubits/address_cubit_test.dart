import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/entities/address.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/use_cases/create_address_use_case.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/use_cases/delete_address_use_case.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/use_cases/get_addresses_use_case.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/use_cases/set_main_address_use_case.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/use_cases/update_address_use_case.dart';
import 'package:fruti_express_jahr_admin/features/addresses/presentation/cubits/address_cubit.dart';
import 'package:fruti_express_jahr_admin/features/addresses/presentation/cubits/address_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockAddressRepository repository;
  late AddressCubit cubit;
  final first = buildAddress();
  final second = buildAddress(id: 'a2');

  setUp(() {
    repository = MockAddressRepository();
    cubit = AddressCubit(
      getAddressesUseCase: GetAddressesUseCase(repository),
      createAddressUseCase: CreateAddressUseCase(repository),
      updateAddressUseCase: UpdateAddressUseCase(repository),
      deleteAddressUseCase: DeleteAddressUseCase(repository),
      setMainAddressUseCase: SetMainAddressUseCase(repository),
    );
    when(
      () => repository.getByUser('u1'),
    ).thenReturn(TaskEither.right([first]));
  });

  tearDown(() => cubit.close());

  test('carga las direcciones', () async {
    await cubit.loadAddresses('u1');

    expect(cubit.state.addresses, [first]);
    expect(cubit.state.isLoading, isFalse);
  });

  test('agrega la dirección creada', () async {
    when(() => repository.create(second)).thenReturn(TaskEither.right(second));
    await cubit.loadAddresses('u1');

    await cubit.createAddress(second);

    expect(cubit.state.addresses, [first, second]);
    expect(cubit.state.operationSuccessful, isTrue);
  });

  test('reemplaza la dirección actualizada', () async {
    final edited = first.copyWith(alias: 'Trabajo');
    when(() => repository.update(edited)).thenReturn(TaskEither.right(edited));
    await cubit.loadAddresses('u1');

    await cubit.updateAddress(edited);

    expect(cubit.state.addresses, [edited]);
  });

  test('quita la dirección eliminada', () async {
    when(() => repository.delete('a1')).thenReturn(TaskEither.right(unit));
    await cubit.loadAddresses('u1');

    await cubit.deleteAddress('a1');

    expect(cubit.state.addresses, isEmpty);
  });

  test('deja una sola dirección principal', () async {
    when(
      () => repository.getByUser('u1'),
    ).thenReturn(TaskEither.right([first.copyWith(isMain: true), second]));
    when(
      () => repository.setAsMain(userId: 'u1', addressId: 'a2'),
    ).thenReturn(TaskEither.right(unit));
    await cubit.loadAddresses('u1');

    await cubit.setAsMainAddress('u1', 'a2');

    expect(cubit.state.addresses.map((a) => a.isMain), [false, true]);
  });

  test('conserva la lista si una operación falla', () async {
    await cubit.loadAddresses('u1');

    await cubit.deleteAddress('');

    expect(cubit.state.addresses, [first]);
    expect(cubit.state.operationError, isNotNull);
    expect(cubit.state.processingAddressId, isNull);
  });

  test('ignora la carga que termina después de reset', () async {
    final response = Completer<Either<Failure, List<Address>>>();
    when(
      () => repository.getByUser('u1'),
    ).thenReturn(TaskEither(() => response.future));

    final loading = cubit.loadAddresses('u1');
    cubit.reset();
    response.complete(right([first]));
    await loading;

    expect(cubit.state, const AddressState());
  });

  test('ignora la creación que termina después de reset', () async {
    final response = Completer<Either<Failure, Address>>();
    when(
      () => repository.create(second),
    ).thenReturn(TaskEither(() => response.future));
    await cubit.loadAddresses('u1');

    final creating = cubit.createAddress(second);
    cubit.reset();
    response.complete(right(second));
    await creating;

    expect(cubit.state, const AddressState());
  });
}

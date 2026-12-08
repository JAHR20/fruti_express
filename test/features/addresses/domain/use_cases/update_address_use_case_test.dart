import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/use_cases/update_address_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockAddressRepository repository;
  late UpdateAddressUseCase useCase;
  final address = buildAddress();

  setUp(() {
    repository = MockAddressRepository();
    useCase = UpdateAddressUseCase(repository);
  });

  test('actualiza una dirección válida', () async {
    when(() => repository.update(address))
        .thenReturn(TaskEither.right(address));

    final result = await useCase.execute(address).run();

    expect(result.toNullable(), address);
  });

  test('rechaza id vacío', () async {
    final result = await useCase.execute(address.copyWith(id: '')).run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidAddressId),
    );
    verifyZeroInteractions(repository);
  });

  test('rechaza datos inválidos', () async {
    final result = await useCase.execute(address.copyWith(state: '')).run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidAddressData),
    );
    verifyZeroInteractions(repository);
  });
}
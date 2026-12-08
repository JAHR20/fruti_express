import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/use_cases/create_address_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockAddressRepository repository;
  late CreateAddressUseCase useCase;
  final address = buildAddress();

  setUp(() {
    repository = MockAddressRepository();
    useCase = CreateAddressUseCase(repository);
  });

  test('crea una dirección válida', () async {
    when(() => repository.create(address))
        .thenReturn(TaskEither.right(address));

    final result = await useCase.execute(address).run();

    expect(result.toNullable(), address);
    verify(() => repository.create(address)).called(1);
  });

  test('no llama al repositorio con datos inválidos', () async {
    final result = await useCase.execute(address.copyWith(street: '')).run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidAddressData),
    );
    verifyZeroInteractions(repository);
  });
}
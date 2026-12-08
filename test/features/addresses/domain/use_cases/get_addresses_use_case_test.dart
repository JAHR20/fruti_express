import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/use_cases/get_addresses_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockAddressRepository repository;
  late GetAddressesUseCase useCase;

  setUp(() {
    repository = MockAddressRepository();
    useCase = GetAddressesUseCase(repository);
  });

  test('devuelve las direcciones del usuario', () async {
    final addresses = [buildAddress()];
    when(() => repository.getByUser('u1'))
        .thenReturn(TaskEither.right(addresses));

    final result = await useCase.execute('u1').run();

    expect(result.toNullable(), addresses);
  });

  test('rechaza usuario vacío', () async {
    final result = await useCase.execute('').run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidUserId),
    );
    verifyZeroInteractions(repository);
  });
}
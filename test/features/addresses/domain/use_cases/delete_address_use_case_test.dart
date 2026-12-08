import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/use_cases/delete_address_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAddressRepository repository;
  late DeleteAddressUseCase useCase;

  setUp(() {
    repository = MockAddressRepository();
    useCase = DeleteAddressUseCase(repository);
  });

  test('elimina por id', () async {
    when(() => repository.delete('a1')).thenReturn(TaskEither.right(unit));

    final result = await useCase.execute('a1').run();

    expect(result.isRight(), isTrue);
    verify(() => repository.delete('a1')).called(1);
  });

  test('rechaza id vacío', () async {
    final result = await useCase.execute(' ').run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidAddressId),
    );
    verifyZeroInteractions(repository);
  });
}
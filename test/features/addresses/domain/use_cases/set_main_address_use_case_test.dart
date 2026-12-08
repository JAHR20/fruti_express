import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/use_cases/set_main_address_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockAddressRepository repository;
  late SetMainAddressUseCase useCase;

  setUp(() {
    repository = MockAddressRepository();
    useCase = SetMainAddressUseCase(repository);
  });

  test('marca la dirección como principal', () async {
    when(() => repository.setAsMain(userId: 'u1', addressId: 'a1'))
        .thenReturn(TaskEither.right(unit));

    final result = await useCase.execute(userId: 'u1', addressId: 'a1').run();

    expect(result.isRight(), isTrue);
  });

  test('rechaza usuario vacío', () async {
    final result = await useCase.execute(userId: '', addressId: 'a1').run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidUserId),
    );
    verifyZeroInteractions(repository);
  });

  test('rechaza dirección vacía', () async {
    final result = await useCase.execute(userId: 'u1', addressId: '').run();

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidAddressId),
    );
    verifyZeroInteractions(repository);
  });
}
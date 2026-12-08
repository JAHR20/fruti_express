import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/get_shipping_rates_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockShippingRepository repository;
  late GetShippingRatesUseCase useCase;

  setUp(() {
    repository = MockShippingRepository();
    useCase = GetShippingRatesUseCase(repository);
  });

  test('devuelve las tarifas', () async {
    final rates = [buildShippingRate()];
    when(() => repository.getRates('b1')).thenReturn(TaskEither.right(rates));

    final result = await useCase.execute('b1').run();

    expect(result.toNullable(), rates);
  });

  test('rechaza una sucursal vacía', () async {
    final result = await useCase.execute('').run();

    expect(result.isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
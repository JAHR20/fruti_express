import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/get_shipping_config_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockShippingRepository repository;
  late GetShippingConfigUseCase useCase;

  setUp(() {
    repository = MockShippingRepository();
    useCase = GetShippingConfigUseCase(repository);
  });

  test('devuelve la configuración', () async {
    final config = buildShippingConfig();
    when(() => repository.getConfig('b1'))
        .thenReturn(TaskEither.right(config));

    final result = await useCase.execute('b1').run();

    expect(result.toNullable(), config);
  });

  test('rechaza una sucursal vacía', () async {
    final result = await useCase.execute(' ').run();

    expect(result.isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
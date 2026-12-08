import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/shipping_quote.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/services/shipping_service.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/calculate_shipping_quote_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

class _MockService extends Mock implements ShippingService {}

class _MockBranch extends Mock implements Branch {}

class _MockQuote extends Mock implements ShippingQuote {}

void main() {
  late MockShippingRepository repository;
  late _MockService service;
  late CalculateShippingQuoteUseCase useCase;
  final branch = _MockBranch();
  final address = buildAddress();

  setUp(() {
    repository = MockShippingRepository();
    service = _MockService();
    useCase = CalculateShippingQuoteUseCase(repository, service);
    when(() => branch.id).thenReturn('b1');
  });

  test('cotiza con la configuración y las tarifas', () async {
    final config = buildShippingConfig();
    final rates = [buildShippingRate()];
    final quote = _MockQuote();
    when(() => repository.getConfig('b1'))
        .thenReturn(TaskEither.right(config));
    when(() => repository.getRates('b1')).thenReturn(TaskEither.right(rates));
    when(
      () => service.calculateQuote(
        branch: branch,
        address: address,
        config: config,
        rates: rates,
      ),
    ).thenReturn(right(quote));

    final result =
        await useCase.execute(branch: branch, address: address).run();

    expect(result.toNullable(), quote);
  });

  test('falla si la sucursal no tiene configuración', () async {
    when(() => repository.getConfig('b1')).thenReturn(TaskEither.right(null));

    final result =
        await useCase.execute(branch: branch, address: address).run();

    expect(
      result.getLeft().toNullable(),
      const Failure.notFound(FailureCode.shippingConfigNotFound),
    );
    verifyNever(() => repository.getRates('b1'));
  });
}
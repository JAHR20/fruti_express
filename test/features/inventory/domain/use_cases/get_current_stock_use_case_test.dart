import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/use_cases/get_current_stock_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockInventoryRepository repository;
  late GetCurrentStockUseCase useCase;

  setUp(() {
    repository = MockInventoryRepository();
    useCase = GetCurrentStockUseCase(repository);
  });

  test('devuelve el stock', () async {
    when(() => repository.getCurrentStock('p1', 'b1'))
        .thenReturn(TaskEither.right(7));

    final result = await useCase.execute('p1', 'b1').run();

    expect(result.toNullable(), 7);
  });

  test('rechaza ids vacíos', () async {
    expect((await useCase.execute('', 'b1').run()).isLeft(), isTrue);
    expect((await useCase.execute('p1', ' ').run()).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
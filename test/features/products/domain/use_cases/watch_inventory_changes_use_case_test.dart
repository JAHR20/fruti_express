import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/watch_inventory_changes_use_case.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  test('entrega los avisos del repositorio', () {
    final repository = MockProductRepository();
    when(() => repository.watchInventoryChanges('b1'))
        .thenAnswer((_) => Stream<void>.value(null));

    final changes =
        WatchInventoryChangesUseCase(repository: repository).execute('b1');

    expect(changes, emitsInOrder([anything, emitsDone]));
  });
}
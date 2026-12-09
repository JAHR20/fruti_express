import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/inventory/domain/use_cases/decrease_stock_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/mocks.dart';

void main() {
  late MockInventoryRepository repository;
  late DecreaseStockUseCase useCase;

  setUp(() {
    repository = MockInventoryRepository();
    useCase = DecreaseStockUseCase(repository);
  });

  run(int quantity, {UserRole role = UserRole.admin}) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        productId: 'p1',
        branchId: 'b1',
        quantity: quantity,
      )
      .run();

  test('manda la cantidad en negativo', () async {
    when(
      () => repository.adjustStockAtomically(
        productId: 'p1',
        branchId: 'b1',
        quantityChange: -3,
      ),
    ).thenReturn(TaskEither.right(unit));

    expect(await run(3), right(unit));
  });

  test('rechaza una cantidad negativa', () async {
    expect((await run(-3)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });

  test('rechaza sin permiso', () async {
    expect((await run(3, role: UserRole.customer)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/use_cases/change_product_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockProductRepository repository;
  late ChangeProductStatusUseCase useCase;

  setUp(() {
    repository = MockProductRepository();
    useCase = ChangeProductStatusUseCase(repository: repository);
    when(() => repository.getById('p1'))
        .thenReturn(TaskEither.right(buildProduct()));
  });

  change(bool newState, {UserRole role = UserRole.admin}) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        productId: 'p1',
        newState: newState,
      )
      .run();

  test('desactiva el producto', () async {
    final inactive = buildProduct(isActive: false);
    when(() => repository.update(inactive))
        .thenReturn(TaskEither.right(inactive));

    expect((await change(false)).toNullable(), inactive);
  });

  test('rechaza si ya está en ese estado', () async {
    expect((await change(true)).isLeft(), isTrue);
  });

  test('rechaza a quien no es admin', () async {
    expect((await change(false, role: UserRole.manager)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });
}
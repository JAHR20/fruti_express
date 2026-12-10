import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/update_branch_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockBranchRepository repository;
  late UpdateBranchUseCase useCase;
  final branch = buildBranch();

  setUpAll(() => registerFallbackValue(buildBranch()));

  setUp(() {
    repository = MockBranchRepository();
    useCase = UpdateBranchUseCase(repository);
    when(() => repository.getById('b1')).thenReturn(TaskEither.right(branch));
  });

  Future<Either<Failure, Branch>> update(
    Branch modified, {
    UserRole role = UserRole.admin,
  }) => useCase
      .execute(currentUser: buildUserWithRole(role), modifiedBranch: modified)
      .run();

  test('actualiza la sucursal', () async {
    final modified = branch.copyWith(name: 'Norte');
    when(() => repository.update(modified))
        .thenReturn(TaskEither.right(modified));

    expect((await update(modified)).toNullable(), modified);
  });

  test('rechaza a quien no es admin', () async {
    expect((await update(branch, role: UserRole.manager)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });

  test('falla si la sucursal no existe', () async {
    when(() => repository.getById('b1')).thenReturn(TaskEither.right(null));

    expect((await update(branch)).isLeft(), isTrue);
    verifyNever(() => repository.update(any()));
  });

  test('rechaza una sucursal sin coordenadas', () async {
    final withoutCoordinates = Branch(
      id: 'b1',
      name: 'Centro',
      street: 'Juárez',
      exteriorNumber: '10',
      postalCode: '64000',
      neighborhood: 'Centro',
      municipality: 'Monterrey',
      state: 'Nuevo León',
      active: true,
      creationDate: DateTime(2026),
    );

    final result = await update(withoutCoordinates);

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.locationCoordinatesRequired),
    );
    verifyNever(() => repository.update(any()));
  });
}
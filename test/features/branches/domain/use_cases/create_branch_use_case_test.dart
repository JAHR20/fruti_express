import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/use_cases/create_branch_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockBranchRepository repository;
  late CreateBranchUseCase useCase;

  setUpAll(() => registerFallbackValue(buildBranch()));

  setUp(() {
    repository = MockBranchRepository();
    useCase = CreateBranchUseCase(repository);
    when(() => repository.getByName('Centro'))
        .thenReturn(TaskEither.right(null));
    when(() => repository.create(any()))
        .thenReturn(TaskEither.right(buildBranch()));
  });

  Future<Either<Failure, Branch>> create({
    String name = ' Centro ',
    String street = 'Juárez',
    String exteriorNumber = '10',
    String postalCode = '64000',
    String neighborhood = 'Centro',
    String municipality = 'Monterrey',
    String state = 'Nuevo León',
    double? latitude = 25.68,
    double? longitude = -100.31,
    UserRole role = UserRole.admin,
  }) => useCase
      .execute(
        currentUser: buildUserWithRole(role),
        name: name,
        street: street,
        exteriorNumber: exteriorNumber,
        postalCode: postalCode,
        neighborhood: neighborhood,
        municipality: municipality,
        state: state,
        latitude: latitude,
        longitude: longitude,
      )
      .run();

  test('crea la sucursal activa y con los datos sin espacios', () async {
    expect((await create()).isRight(), isTrue);

    final sent =
        verify(() => repository.create(captureAny())).captured.single
            as Branch;
    expect(sent.name, 'Centro');
    expect(sent.active, isTrue);
  });

  test('rechaza a quien no es admin', () async {
    expect((await create(role: UserRole.manager)).isLeft(), isTrue);
    verifyZeroInteractions(repository);
  });

  final blanks = <String, Future<Either<Failure, Branch>> Function()>{
    'nombre': () => create(name: ' '),
    'calle': () => create(street: ' '),
    'número exterior': () => create(exteriorNumber: ' '),
    'código postal': () => create(postalCode: ' '),
    'colonia': () => create(neighborhood: ' '),
    'municipio': () => create(municipality: ' '),
    'estado': () => create(state: ' '),
  };
  blanks.forEach((campo, run) {
    test('rechaza si falta $campo', () async {
      final result = await run();

      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.missingRequiredFields),
      );
      verifyZeroInteractions(repository);
    });
  });

  test('rechaza si faltan las coordenadas', () async {
    for (final result in [
      await create(latitude: null),
      await create(longitude: null),
    ]) {
      expect(
        result.getLeft().toNullable(),
        const Failure.validation(FailureCode.locationCoordinatesRequired),
      );
    }
  });

  test('rechaza un nombre repetido', () async {
    when(() => repository.getByName('Centro'))
        .thenReturn(TaskEither.right(buildBranch()));

    final result = await create();

    expect(
      result.getLeft().toNullable(),
      const Failure.alreadyExists(FailureCode.branchNameAlreadyExists),
    );
    verifyNever(() => repository.create(any()));
  });
}
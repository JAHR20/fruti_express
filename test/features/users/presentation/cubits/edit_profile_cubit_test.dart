import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/user_profile.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/use_cases/update_profile_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/edit_profile_cubit.dart';
import 'package:fruti_express_jahr_admin/features/users/presentation/cubits/edit_profile_state.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockUserRepository repository;
  late EditProfileCubit cubit;
  final profile = buildUserProfile();
  final owner = buildAppUser(id: 'u1');

  setUp(() {
    repository = MockUserRepository();
    cubit = EditProfileCubit(
      updateProfileUseCase: UpdateProfileUseCase(repository),
    );
    when(() => repository.update(profile))
        .thenReturn(TaskEither.right(profile));
  });

  tearDown(() => cubit.close());

  test('empieza en el estado inicial', () {
    expect(cubit.state, const EditProfileState.initial());
  });

  test('guarda el perfil: saving y luego success', () async {
    final states = <EditProfileState>[];
    cubit.stream.listen(states.add);

    await cubit.updateProfile(currentUser: owner, profileToEdit: profile);
    await pumpEventQueue();

    expect(states, [
      const EditProfileState.saving(),
      const EditProfileState.success(),
    ]);
  });

  test('muestra un error si no tiene permiso', () async {
    final stranger = buildAppUser(id: 'x1', role: UserRole.customer);

    await cubit.updateProfile(currentUser: stranger, profileToEdit: profile);

    expect(cubit.state, isA<EditProfileError>());
    verifyNever(() => repository.update(profile));
  });

  test('un doble toque guarda una sola vez', () async {
    final response = Completer<Either<Failure, UserProfile>>();
    when(() => repository.update(profile))
        .thenReturn(TaskEither(() => response.future));

    final firstTap =
        cubit.updateProfile(currentUser: owner, profileToEdit: profile);
    final secondTap =
        cubit.updateProfile(currentUser: owner, profileToEdit: profile);
    response.complete(right(profile));
    await Future.wait([firstTap, secondTap]);

    verify(() => repository.update(profile)).called(1);
  });
}
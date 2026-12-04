import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/auth/domain/use_cases/auth_state_changes_use_case.dart';
import 'package:fruti_express_jahr_admin/features/auth/domain/use_cases/check_auth_status_use_case.dart';
import 'package:fruti_express_jahr_admin/features/auth/domain/use_cases/login_use_case.dart';
import 'package:fruti_express_jahr_admin/features/auth/domain/use_cases/logout_use_case.dart';
import 'package:fruti_express_jahr_admin/features/auth/domain/use_cases/register_use_case.dart';
import 'package:fruti_express_jahr_admin/features/auth/domain/use_cases/sign_in_with_google_use_case.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/auth_state.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:mocktail/mocktail.dart';

class MockLogin extends Mock implements LoginUseCase {}

class MockRegister extends Mock implements RegisterUseCase {}

class MockLogout extends Mock implements LogoutUseCase {}

class MockCheckAuthStatus extends Mock implements CheckAuthStatusUseCase {}

class MockSignInWithGoogle extends Mock implements SignInWithGoogleUseCase {}

class MockAuthStateChanges extends Mock implements AuthStateChangesUseCase {}

class MockAppUser extends Mock implements AppUser {}

void main() {
  late MockLogin login;
  late MockRegister register;
  late MockLogout logout;
  late MockCheckAuthStatus checkAuthStatus;
  late MockSignInWithGoogle signInWithGoogle;
  late MockAuthStateChanges authStateChanges;
  late StreamController<AppUser?> sessionChanges;
  late AppUser user;
  late AuthCubit cubit;

  setUp(() {
    login = MockLogin();
    register = MockRegister();
    logout = MockLogout();
    checkAuthStatus = MockCheckAuthStatus();
    signInWithGoogle = MockSignInWithGoogle();
    authStateChanges = MockAuthStateChanges();
    sessionChanges = StreamController<AppUser?>.broadcast();
    user = MockAppUser();

    // El cubit empieza a escuchar la sesión al construirse.
    when(() => authStateChanges()).thenAnswer((_) => sessionChanges.stream);

    cubit = AuthCubit(
      loginUseCase: login,
      registerUseCase: register,
      logoutUseCase: logout,
      checkAuthStatusUseCase: checkAuthStatus,
      signInWithGoogleUseCase: signInWithGoogle,
      authStateChangesUseCase: authStateChanges,
    );
  });

  tearDown(() async {
    await cubit.close();
    await sessionChanges.close();
  });

  /// Ejecuta una acción y devuelve los estados que emitió el cubit.
  Future<List<AuthState>> run(Future<void> Function() action) async {
    final states = <AuthState>[];
    final subscription = cubit.stream.listen(states.add);

    await action();
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    return states;
  }

  test('empieza sin sesión conocida', () {
    expect(cubit.state, const AuthState.initial());
  });

  group('sesión por stream', () {
    test('un usuario que llega por el stream queda autenticado', () async {
      final states = await run(() async => sessionChanges.add(user));

      expect(states, [AuthState.authenticated(user)]);
    });

    test('una sesión nula del stream no cambia el estado', () async {
      final states = await run(() async => sessionChanges.add(null));

      expect(states, isEmpty);
    });

    test('al cerrar el cubit deja de escuchar la sesión', () async {
      await cubit.close();

      // Si siguiera escuchando, emitir con el cubit cerrado lanzaría un error.
      sessionChanges.add(user);
      await Future<void>.delayed(Duration.zero);
    });

    test(
      'un error del stream de sesión no rompe la app ni cambia el estado',
      () async {
        final states = await run(
          () async =>
              sessionChanges.addError(Exception('sin red al renovar el token')),
        );

        expect(states, isEmpty);
      },
    );
  });

  group('checkStatus', () {
    test('con sesión guardada: loading y luego authenticated', () async {
      when(() => checkAuthStatus()).thenReturn(TaskEither.right(user));

      final states = await run(cubit.checkStatus);

      expect(states, [
        const AuthState.loading(),
        AuthState.authenticated(user),
      ]);
    });

    test('sin sesión: loading y luego unauthenticated', () async {
      when(() => checkAuthStatus()).thenReturn(TaskEither.right(null));

      final states = await run(cubit.checkStatus);

      expect(states, [
        const AuthState.loading(),
        const AuthState.unauthenticated(),
      ]);
    });

    test('un fallo se traduce a un mensaje', () async {
      when(() => checkAuthStatus()).thenReturn(
        TaskEither.left(
          const Failure.server(FailureCode.networkConnectionFailed),
        ),
      );

      final states = await run(cubit.checkStatus);

      expect(states, [
        const AuthState.loading(),
        const AuthState.error('No hay conexión a internet. Revisa tu red.'),
      ]);
    });
  });

  group('login', () {
    test('credenciales correctas: loading y luego authenticated', () async {
      when(
        () => login('ana@test.com', 'secreto'),
      ).thenReturn(TaskEither.right(user));

      final states = await run(() => cubit.login('ana@test.com', 'secreto'));

      expect(states, [
        const AuthState.loading(),
        AuthState.authenticated(user),
      ]);
    });

    test('credenciales incorrectas: muestra el mensaje de acceso', () async {
      when(() => login('ana@test.com', 'mala')).thenReturn(
        TaskEither.left(
          const Failure.unauthorized(FailureCode.invalidLoginCredentials),
        ),
      );

      final states = await run(() => cubit.login('ana@test.com', 'mala'));

      expect(states, [
        const AuthState.loading(),
        const AuthState.error(
          'Correo o contraseña incorrectos. Por favor, verifica tus datos.',
        ),
      ]);
    });
  });

  group('register', () {
    test('con sesión inmediata queda autenticado', () async {
      when(
        () => register(email: 'ana@test.com', password: 'secreto'),
      ).thenReturn(TaskEither.right(user));

      final states = await run(
        () => cubit.register(email: 'ana@test.com', password: 'secreto'),
      );

      expect(states, [
        const AuthState.loading(),
        AuthState.authenticated(user),
      ]);
    });

    test('si hay que confirmar el correo, queda pendiente', () async {
      when(
        () => register(email: 'ana@test.com', password: 'secreto'),
      ).thenReturn(TaskEither.right(null));

      final states = await run(
        () => cubit.register(email: 'ana@test.com', password: 'secreto'),
      );

      expect(states, [
        const AuthState.loading(),
        const AuthState.emailConfirmationPending(),
      ]);
    });

    test('una contraseña débil muestra su mensaje', () async {
      when(() => register(email: 'ana@test.com', password: '123')).thenReturn(
        TaskEither.left(const Failure.validation(FailureCode.weakPassword)),
      );

      final states = await run(
        () => cubit.register(email: 'ana@test.com', password: '123'),
      );

      expect(
        states.last,
        const AuthState.error(
          'La contraseña debe tener al menos 6 caracteres.',
        ),
      );
    });

    test('un correo ya registrado muestra su mensaje', () async {
      when(
        () => register(email: 'ana@test.com', password: 'secreto'),
      ).thenReturn(
        TaskEither.left(
          const Failure.alreadyExists(FailureCode.userAlreadyRegistered),
        ),
      );

      final states = await run(
        () => cubit.register(email: 'ana@test.com', password: 'secreto'),
      );

      expect(
        states.last,
        const AuthState.error(
          'Este correo ya está registrado en Fruti Express.',
        ),
      );
    });
  });

  group('Google', () {
    test('correcto: loading y luego authenticated', () async {
      when(() => signInWithGoogle()).thenReturn(TaskEither.right(user));

      final states = await run(cubit.signInWithGoogle);

      expect(states, [
        const AuthState.loading(),
        AuthState.authenticated(user),
      ]);
    });

    test('un fallo se traduce a un mensaje', () async {
      when(() => signInWithGoogle()).thenReturn(
        TaskEither.left(
          const Failure.server(FailureCode.networkConnectionFailed),
        ),
      );

      final states = await run(cubit.signInWithGoogle);

      expect(
        states.last,
        const AuthState.error('No hay conexión a internet. Revisa tu red.'),
      );
    });
  });

  group('logout', () {
    test('correcto: loading y luego unauthenticated', () async {
      when(() => logout()).thenReturn(TaskEither<Failure, void>.right(null));
      final states = await run(cubit.logout);

      expect(states, [
        const AuthState.loading(),
        const AuthState.unauthenticated(),
      ]);
    });

    test('un fallo se traduce a un mensaje', () async {
      when(() => logout()).thenReturn(
        TaskEither.left(
          const Failure.server(FailureCode.networkConnectionFailed),
        ),
      );

      final states = await run(cubit.logout);

      expect(
        states.last,
        const AuthState.error('No hay conexión a internet. Revisa tu red.'),
      );
    });
  });
}

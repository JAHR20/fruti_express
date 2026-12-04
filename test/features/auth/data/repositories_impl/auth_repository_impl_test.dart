import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:fruti_express_jahr_admin/features/auth/data/datasources/auth_remote_datasource.dart';
import 'package:fruti_express_jahr_admin/features/auth/data/repositories_impl/auth_repository_impl.dart';
import 'package:fruti_express_jahr_admin/features/users/data/models/app_user_model.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/entities/app_user.dart';
import 'package:mocktail/mocktail.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockAppUserModel extends Mock implements AppUserModel {}

class MockAppUser extends Mock implements AppUser {}

void main() {
  late MockAuthRemoteDataSource remote;
  late AuthRepositoryImpl repository;
  late MockAppUserModel model;
  late MockAppUser user;

  setUp(() {
    remote = MockAuthRemoteDataSource();
    repository = AuthRepositoryImpl(remote);
    model = MockAppUserModel();
    user = MockAppUser();
    when(() => model.toEntity()).thenReturn(user);
  });

  /// Ejecuta la tarea y devuelve su fallo (el test falla si no hubo fallo).
  Future<Failure> failureOf<T>(ResultTask<T> task) async =>
      (await task.run()).fold<Failure>((failure) => failure, (_) => fail('Debía fallar'));

  group('deleteAccount', () {
    test('si la función responde bien, termina bien', () async {
      when(() => remote.deleteAccount()).thenAnswer((_) async {});

      final result = await repository.deleteAccount().run();

      expect(result.isRight(), isTrue);
      verify(() => remote.deleteAccount()).called(1);
    });

    test('409 (pedidos en curso) es accountHasPendingOrders', () async {
      when(() => remote.deleteAccount())
          .thenThrow(FunctionException(status: 409));

      expect(
        await failureOf(repository.deleteAccount()),
        const Failure.validation(FailureCode.accountHasPendingOrders),
      );
    });

    test('401 es acceso denegado', () async {
      when(() => remote.deleteAccount())
          .thenThrow(FunctionException(status: 401));

      expect(
        await failureOf(repository.deleteAccount()),
        const Failure.unauthorized(FailureCode.accessDenied),
      );
    });

    test('403 (cuenta de personal) es permiso denegado', () async {
      when(() => remote.deleteAccount())
          .thenThrow(FunctionException(status: 403));

      expect(
        await failureOf(repository.deleteAccount()),
        const Failure.unauthorized(FailureCode.permissionDenied),
      );
    });

    test('cualquier otro código es "no se pudo eliminar la cuenta"', () async {
      when(() => remote.deleteAccount())
          .thenThrow(FunctionException(status: 500));

      expect(
        await failureOf(repository.deleteAccount()),
        const Failure.server(FailureCode.accountDeletionFailed),
      );
    });

    test('un corte de red se trata como falla de conexión', () async {
      when(() => remote.deleteAccount())
          .thenThrow(Exception('SocketException: sin red'));

      expect(
        await failureOf(repository.deleteAccount()),
        const Failure.server(FailureCode.networkConnectionFailed),
      );
    });
  });

  group('login', () {
    test('devuelve el usuario convertido a entidad', () async {
      when(() => remote.login('ana@test.com', 'secreto'))
          .thenAnswer((_) async => model);

      final result = await repository.login('ana@test.com', 'secreto').run();

      expect(result, Right<Failure, AppUser>(user));
    });

    test('credenciales incorrectas', () async {
      when(() => remote.login('ana@test.com', 'mala'))
          .thenThrow(AuthException('Invalid login credentials'));

      expect(
        await failureOf(repository.login('ana@test.com', 'mala')),
        const Failure.unauthorized(FailureCode.invalidLoginCredentials),
      );
    });
  });

  group('register', () {
    test('con sesión inmediata devuelve el usuario', () async {
      when(() => remote.register(email: 'ana@test.com', password: 'secreto'))
          .thenAnswer((_) async => model);

      final result = await repository
          .register(email: 'ana@test.com', password: 'secreto')
          .run();

      expect(result, Right<Failure, AppUser?>(user));
    });

    test('si hay que confirmar el correo devuelve null', () async {
      when(() => remote.register(email: 'ana@test.com', password: 'secreto'))
          .thenAnswer((_) async => null);

      final result = await repository
          .register(email: 'ana@test.com', password: 'secreto')
          .run();

      expect(result, const Right<Failure, AppUser?>(null));
    });

    test('un correo ya registrado', () async {
      when(() => remote.register(email: 'ana@test.com', password: 'secreto'))
          .thenThrow(AuthException('User already registered'));

      expect(
        await failureOf(
          repository.register(email: 'ana@test.com', password: 'secreto'),
        ),
        const Failure.alreadyExists(FailureCode.userAlreadyRegistered),
      );
    });

    test('una contraseña débil', () async {
      when(() => remote.register(email: 'ana@test.com', password: '123'))
          .thenThrow(AuthException('Password should be at least 6 characters'));

      expect(
        await failureOf(
          repository.register(email: 'ana@test.com', password: '123'),
        ),
        const Failure.validation(FailureCode.weakPassword),
      );
    });
  });

  group('getCurrentUser', () {
    test('sin sesión devuelve null', () async {
      when(() => remote.getCurrentUser()).thenAnswer((_) async => null);

      final result = await repository.getCurrentUser().run();

      expect(result, const Right<Failure, AppUser?>(null));
    });

    test('con sesión devuelve el usuario', () async {
      when(() => remote.getCurrentUser()).thenAnswer((_) async => model);

      final result = await repository.getCurrentUser().run();

      expect(result, Right<Failure, AppUser?>(user));
    });
  });

  group('logout y Google', () {
    test('cerrar sesión termina bien', () async {
      when(() => remote.logout()).thenAnswer((_) async {});

      final result = await repository.logout().run();

      expect(result.isRight(), isTrue);
    });

    test('Google devuelve el usuario', () async {
      when(() => remote.signInWithGoogle()).thenAnswer((_) async => model);

      final result = await repository.signInWithGoogle().run();

      expect(result, Right<Failure, AppUser>(user));
    });

    test('si Google no da el token, es un error genérico', () async {
      when(() => remote.signInWithGoogle())
          .thenThrow(Exception('No se pudo obtener el token de Google'));

      final failure = await failureOf(repository.signInWithGoogle());

      expect(failure, isA<ServerFailure>());
    });
  });

  group('authStateChanges', () {
    test('convierte los modelos en entidades y deja pasar los nulos', () async {
      when(() => remote.authStateChanges)
          .thenAnswer((_) => Stream<AppUserModel?>.fromIterable([model, null]));

      final events = await repository.authStateChanges.toList();

      expect(events, [user, null]);
    });
  });
}
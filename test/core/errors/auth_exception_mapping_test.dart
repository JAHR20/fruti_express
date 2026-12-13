import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/errors/supabase_handle_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _Handler with SupabaseHandleException {}

void main() {
  final handler = _Handler();

  test('una cuenta desactivada tiene su propio mensaje', () {
    final failure = handler.handleException(
      AuthException('User is banned'),
      StackTrace.empty,
    );

    expect(failure, const Failure.unauthorized(FailureCode.accountDeactivated));
  });

  test('las credenciales incorrectas siguen igual', () {
    final failure = handler.handleException(
      AuthException('Invalid login credentials'),
      StackTrace.empty,
    );

    expect(
      failure,
      const Failure.unauthorized(FailureCode.invalidLoginCredentials),
    );
  });

  test('un pedido de una cuenta desactivada tiene su mensaje', () {
    final failure = handler.handleException(
      const PostgrestException(
        message: 'Tu cuenta está desactivada.',
        code: 'P0001',
      ),
      StackTrace.empty,
    );

    expect(failure, const Failure.unauthorized(FailureCode.accountDeactivated));
  });

  test('otros errores de autenticación conservan el detalle', () {
    final failure = handler.handleException(
      AuthException('algo raro'),
      StackTrace.empty,
    );

    expect(
      failure,
      Failure.server(FailureCode.authError, params: {'detail': 'algo raro'}),
    );
  });
}

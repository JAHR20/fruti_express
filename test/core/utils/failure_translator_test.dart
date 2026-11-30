import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/utils/failure_translator.dart';
import 'package:fruti_express_jahr_admin/core/utils/unit_formatter.dart';
import 'package:fruti_express_jahr_admin/features/products/domain/enums/measurement_unit.dart';

void main() {
  group('cobertura', () {
    test('todos los códigos devuelven un mensaje legible', () {
      final invalid = <String>[];

      for (final code in FailureCode.values) {
        final message = translateFailure(Failure.badRequest(code));
        if (message.trim().isEmpty ||
            message.contains('null') ||
            message.contains('Instance of')) {
          invalid.add(code.name);
        }
      }

      expect(invalid, isEmpty);
    });

    test(
      'todas las variantes de Failure dan el mismo mensaje para un código',
      () {
        const code = FailureCode.accessDenied;
        final failures = <String, Failure>{
          'validation': const Failure.validation(code),
          'unauthorized': const Failure.unauthorized(code),
          'badRequest': const Failure.badRequest(code),
          'alreadyExists': const Failure.alreadyExists(code),
          'server': const Failure.server(code),
          'insufficientStock': const Failure.insufficientStock(code),
          'notFound': const Failure.notFound(code),
        };

        for (final entry in failures.entries) {
          expect(
            translateFailure(entry.value),
            'Acceso denegado.',
            reason: 'variante ${entry.key}',
          );
        }
      },
    );
  });

  group('mensajes clave', () {
    test('cuenta con pedidos en curso (igual al del servidor)', () {
      expect(
        translateFailure(
          const Failure.badRequest(FailureCode.accountHasPendingOrders),
        ),
        'Tienes pedidos en curso. Podrás eliminar tu cuenta cuando terminen.',
      );
    });

    test('credenciales incorrectas', () {
      expect(
        translateFailure(
          const Failure.unauthorized(FailureCode.invalidLoginCredentials),
        ),
        'Correo o contraseña incorrectos. Por favor, verifica tus datos.',
      );
    });

    test('sin conexión', () {
      expect(
        translateFailure(
          const Failure.server(FailureCode.networkConnectionFailed),
        ),
        'No hay conexión a internet. Revisa tu red.',
      );
    });

    test('pedido de tarjeta que requiere reembolso menciona el reembolso', () {
      final message = translateFailure(
        const Failure.badRequest(FailureCode.cardOrderNeedsRefund),
      );

      expect(message, contains('reembolso'));
    });
  });

  group('mensajes con parámetros', () {
    test('authError usa el detalle recibido', () {
      expect(
        translateFailure(
          const Failure.unauthorized(
            FailureCode.authError,
            params: {'detail': 'Token expirado'},
          ),
        ),
        'Error de autenticación: Token expirado',
      );
    });

    test('authError sin detalle dice Desconocido', () {
      expect(
        translateFailure(const Failure.unauthorized(FailureCode.authError)),
        'Error de autenticación: Desconocido',
      );
    });

    test('databaseError usa código y mensaje', () {
      expect(
        translateFailure(
          const Failure.server(
            FailureCode.databaseError,
            params: {'errorCode': '23505', 'errorMsg': 'duplicado'},
          ),
        ),
        'Error de base de datos (23505): duplicado',
      );
    });

    test('databaseError sin parámetros usa valores por defecto', () {
      expect(
        translateFailure(const Failure.server(FailureCode.databaseError)),
        'Error de base de datos (000): Error interno',
      );
    });

    test('serverError usa el mensaje o uno por defecto', () {
      expect(
        translateFailure(
          const Failure.server(
            FailureCode.serverError,
            params: {'errorMsg': 'timeout'},
          ),
        ),
        'Ocurrió un error en el servidor: timeout',
      );
      expect(
        translateFailure(const Failure.server(FailureCode.serverError)),
        'Ocurrió un error en el servidor: Error de conexión',
      );
    });
  });

  group('insufficientStock', () {
    final piece = MeasurementUnit.piece;

    test('muestra producto y stock con el formato de su unidad', () {
      final message = translateFailure(
        Failure.insufficientStock(
          FailureCode.insufficientStock,
          params: {'productName': 'Manzana', 'stock': 5, 'unit': piece.name},
        ),
      );

      expect(
        message,
        'El producto Manzana no tiene suficiente stock. '
        '(Solo hay disponibles: ${piece.format(5)})',
      );
    });

    test('acepta el stock como texto', () {
      final fromInt = translateFailure(
        Failure.insufficientStock(
          FailureCode.insufficientStock,
          params: {'productName': 'Manzana', 'stock': 5, 'unit': piece.name},
        ),
      );
      final fromString = translateFailure(
        Failure.insufficientStock(
          FailureCode.insufficientStock,
          params: {'productName': 'Manzana', 'stock': '5', 'unit': piece.name},
        ),
      );

      expect(fromString, fromInt);
    });

    test('una unidad desconocida se trata como pieza', () {
      final unknown = translateFailure(
        const Failure.insufficientStock(
          FailureCode.insufficientStock,
          params: {'productName': 'Manzana', 'stock': 5, 'unit': 'xyz'},
        ),
      );

      expect(unknown, contains(piece.format(5)));
    });

    test('sin parámetros usa "producto" y stock cero', () {
      expect(
        translateFailure(
          const Failure.insufficientStock(FailureCode.insufficientStock),
        ),
        'El producto producto no tiene suficiente stock. '
        '(Solo hay disponibles: ${piece.format(0)})',
      );
    });
  });

  group('couponMinAmountNotMet', () {
    test('sin monto faltante da el mensaje general', () {
      expect(
        translateFailure(
          const Failure.badRequest(FailureCode.couponMinAmountNotMet),
        ),
        'El total de tu carrito no alcanza el monto mínimo requerido '
        'para usar este cupón.',
      );
    });

    test('con monto faltante lo muestra en pesos', () {
      final message = translateFailure(
        const Failure.badRequest(
          FailureCode.couponMinAmountNotMet,
          params: {'missingAmount': 5000},
        ),
      );

      expect(
        message,
        'Agrega \$50.00 más a tu carrito para poder usar este cupón.',
      );
    });
  });
}

import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/errors/supabase_handle_exception.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _Handler with SupabaseHandleException {}

FailureCode codeOf(Failure f) => f.when(
  validation: (c, _) => c,
  unauthorized: (c, _) => c,
  badRequest: (c, _) => c,
  alreadyExists: (c, _) => c,
  server: (c, _) => c,
  notFound: (c) => c,
  insufficientStock: (c, _) => c,
);

Map<String, dynamic>? paramsOf(Failure f) => f.when(
  validation: (_, p) => p,
  unauthorized: (_, p) => p,
  badRequest: (_, p) => p,
  alreadyExists: (_, p) => p,
  server: (_, p) => p,
  notFound: (_) => null,
  insufficientStock: (_, p) => p,
);

void main() {
  final handler = _Handler();

  Failure handle(Object error) =>
      handler.handleException(error, StackTrace.empty);

  Failure rpc(String message) =>
      handle(PostgrestException(message: message, code: 'P0001'));

  group('Failure', () {
    test('si ya es un Failure lo devuelve sin tocarlo', () {
      const failure = Failure.unauthorized(FailureCode.accessDenied);

      expect(identical(handle(failure), failure), isTrue);
    });
  });

  group('AuthException', () {
    test('credenciales inválidas', () {
      expect(
        handle(AuthException('Invalid login credentials')),
        const Failure.unauthorized(FailureCode.invalidLoginCredentials),
      );
    });

    test('usuario ya registrado', () {
      expect(
        handle(AuthException('User already registered')),
        const Failure.alreadyExists(FailureCode.userAlreadyRegistered),
      );
    });

    test('contraseña débil', () {
      expect(
        handle(AuthException('Password should be at least 6 characters')),
        const Failure.validation(FailureCode.weakPassword),
      );
    });

    test('un mensaje desconocido conserva el detalle', () {
      final failure = handle(AuthException('Algo raro'));

      expect(failure, isA<ServerFailure>());
      expect(codeOf(failure), FailureCode.authError);
      expect(paramsOf(failure), {'detail': 'Algo raro'});
    });
  });

  group('PostgrestException por código', () {
    test('23505 es registro duplicado', () {
      expect(
        handle(PostgrestException(message: 'dup', code: '23505')),
        const Failure.alreadyExists(FailureCode.databaseRecordExists),
      );
    });

    test('42501 es acceso denegado', () {
      expect(
        handle(PostgrestException(message: 'rls', code: '42501')),
        const Failure.unauthorized(FailureCode.accessDenied),
      );
    });

    test('PGRST116 es registro no encontrado', () {
      expect(
        handle(PostgrestException(message: 'vacío', code: 'PGRST116')),
        const Failure.server(FailureCode.databaseRecordNotFound),
      );
    });

    test('un código desconocido conserva código y mensaje', () {
      final failure = handle(
        PostgrestException(message: 'algo falló', code: '99999'),
      );

      expect(codeOf(failure), FailureCode.databaseError);
      expect(paramsOf(failure), {
        'errorCode': '99999',
        'errorMsg': 'algo falló',
      });
    });
  });

  group('errores de funciones SQL (P0001)', () {
    final cases = <String, Failure>{
      // Sesión y permisos
      'Usuario no está autenticado': const Failure.unauthorized(
        FailureCode.accessDenied,
      ),
      'Esta sucursal no es la tuya': const Failure.unauthorized(
        FailureCode.noPermissionInBranch,
      ),
      // Sucursal y envío
      'La sucursal no está disponible': const Failure.validation(
        FailureCode.branchNotAvailable,
      ),
      'La sucursal no tiene configurado el envío': const Failure.validation(
        FailureCode.deliveryNotAvailable,
      ),
      // Productos y stock
      'El pedido no tiene productos': const Failure.validation(
        FailureCode.emptyOrderItems,
      ),
      'Stock insuficiente para Manzana': const Failure.validation(
        FailureCode.insufficientAvailableStock,
      ),
      'Producto no disponible en esta sucursal': const Failure.validation(
        FailureCode.productNotInBranch,
      ),
      'Producto no encontrado': const Failure.validation(
        FailureCode.productNotInBranch,
      ),
      'El producto no existe en esta sucursal': const Failure.server(
        FailureCode.inventoryRecordNotFound,
      ),
      // Cupones
      'No alcanza el mínimo de compra': const Failure.validation(
        FailureCode.couponMinAmountNotMet,
      ),
      'Cupón vencido': const Failure.validation(
        FailureCode.couponExpiredOrInactive,
      ),
      // Dirección y cobertura
      'Código postal sin cobertura': const Failure.validation(
        FailureCode.outsideCoverage,
      ),
      'Fuera de la zona de entrega': const Failure.validation(
        FailureCode.outsideDeliveryZone,
      ),
      'Dirección de entrega inválida': const Failure.validation(
        FailureCode.invalidDeliveryAddress,
      ),
      // Cancelaciones y entrega
      'Motivo de cancelación inválido': const Failure.validation(
        FailureCode.invalidCancellationReason,
      ),
      'El pedido ya no se puede cancelar': const Failure.validation(
        FailureCode.orderNotCancellable,
      ),
      'El pedido no está listo para salir a ruta': const Failure.validation(
        FailureCode.orderNotReadyToDepart,
      ),
      'Código incorrecto': const Failure.validation(
        FailureCode.incorrectDeliveryCode,
      ),
      'El pedido no está en camino': const Failure.validation(
        FailureCode.orderNotInTransit,
      ),
      'Pedido no encontrado': const Failure.server(FailureCode.orderNotFound),
      'Este pedido no te está asignado': const Failure.unauthorized(
        FailureCode.orderNotAssigned,
      ),
      'Este pedido no pertenece a tu sucursal': const Failure.unauthorized(
        FailureCode.orderNotInYourBranch,
      ),
      'Motivo de entrega fallida no válido': const Failure.validation(
        FailureCode.invalidFailureReason,
      ),
      'Este pedido está pagado con tarjeta y requiere un reembolso':
          const Failure.validation(FailureCode.cardOrderNeedsRefund),
      'Los pedidos con tarjeta se confirman al acreditarse':
          const Failure.validation(FailureCode.cardOrderNotConfirmable),
      'El pedido no está pendiente de confirmación': const Failure.validation(
        FailureCode.orderNotPending,
      ),
      'El pedido debe estar confirmado': const Failure.validation(
        FailureCode.orderNotConfirmed,
      ),
      'El repartidor no es válido para esta sucursal': const Failure.validation(
        FailureCode.invalidDriverForBranch,
      ),
    };

    for (final entry in cases.entries) {
      test('"${entry.key}"', () {
        expect(rpc(entry.key), entry.value);
      });
    }

    test('mayúsculas y minúsculas no importan', () {
      expect(
        rpc('PRODUCTO NO ENCONTRADO'),
        const Failure.validation(FailureCode.productNotInBranch),
      );
    });

    test('un mensaje que no se reconoce es un error genérico', () {
      expect(
        rpc('algo que nadie esperaba'),
        const Failure.server(FailureCode.genericError),
      );
    });

    group('el orden de las reglas importa', () {
      test('un mensaje de cupón con "código" es un error de cupón', () {
        expect(
          rpc('El código del cupón no es válido'),
          const Failure.validation(FailureCode.couponExpiredOrInactive),
        );
      });

      test('"código postal" es cobertura y no código de entrega', () {
        expect(
          rpc('Tu código postal no está en la zona'),
          const Failure.validation(FailureCode.outsideCoverage),
        );
      });
    });
  });

  group('red y errores genéricos', () {
    test('SocketException es falla de conexión', () {
      expect(
        handle(const SocketException('sin red')),
        const Failure.server(FailureCode.networkConnectionFailed),
      );
    });

    test('un error cuyo texto menciona SocketException también', () {
      expect(
        handle(Exception('ClientException: SocketException: sin red')),
        const Failure.server(FailureCode.networkConnectionFailed),
      );
    });

    test('cualquier otra excepción es un error genérico con su detalle', () {
      final failure = handle(Exception('boom'));

      expect(codeOf(failure), FailureCode.genericError);
      expect(paramsOf(failure), {'detail': 'Exception: boom'});
    });
  });

  group('toResultStream', () {
    test('cada dato sale como Right con la conversión aplicada', () async {
      final events = await handler
          .toResultStream<int, String>(
            Stream.fromIterable([1, 2]),
            (n) => 'n$n',
          )
          .toList();

      expect(events.map((e) => e.getOrElse((_) => '?')).toList(), ['n1', 'n2']);
    });

    test('un error sale como Left y el flujo sigue vivo', () async {
      final controller = StreamController<int>();
      final future = handler
          .toResultStream<int, String>(controller.stream, (n) => 'n$n')
          .toList();

      controller
        ..add(1)
        ..addError(Exception('boom'))
        ..add(2);
      await controller.close();
      final events = await future;

      expect(events.map((e) => e.isRight()).toList(), [true, false, true]);
    });

    test('si la conversión lanza, sale un Left', () async {
      final events = await handler
          .toResultStream<int, String>(
            Stream.value(1),
            (_) => throw Exception('no se pudo convertir'),
          )
          .toList();

      expect(events, hasLength(1));
      expect(events.first.isLeft(), isTrue);
    });
  });
}

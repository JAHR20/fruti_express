// lib/core/errors/supabase_handle_exception.dart
import 'dart:async';
import 'dart:io';

import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/types/result.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';

mixin SupabaseHandleException {
  Failure handleException(Object error, StackTrace stackTrace) {
    if (error is Failure) return error;
    if (error is AuthException) {
      if (error.message.toLowerCase().contains('banned')) {
        return const Failure.unauthorized(FailureCode.accountDeactivated);
      }
      return switch (error.message) {
        'Invalid login credentials' => const Failure.unauthorized(
          FailureCode.invalidLoginCredentials,
        ),
        'User already registered' => const Failure.alreadyExists(
          FailureCode.userAlreadyRegistered,
        ),
        'Password should be at least 6 characters' => const Failure.validation(
          FailureCode.weakPassword,
        ),
        _ => Failure.server(
          FailureCode.authError,
          params: {'detail': error.message},
        ),
      };
    }

    if (error is PostgrestException) {
      return switch (error.code) {
        '23505' => const Failure.alreadyExists(
          FailureCode.databaseRecordExists,
        ),
        '42501' => const Failure.unauthorized(FailureCode.accessDenied),
        'PGRST116' => const Failure.server(FailureCode.databaseRecordNotFound),
        'P0001' => _parseRpcError(error.message),
        _ => Failure.server(
          FailureCode.databaseError,
          params: {'errorCode': error.code, 'errorMsg': error.message},
        ),
      };
    }

    if (error is SocketException ||
        error.toString().contains('SocketException')) {
      return const Failure.server(FailureCode.networkConnectionFailed);
    }

    return Failure.server(
      FailureCode.genericError,
      params: {'detail': error.toString()},
    );
  }

  ResultStream<T> toResultStream<M, T>(
    Stream<M> source,
    T Function(M data) map,
  ) {
    return source.transform(
      StreamTransformer<M, Either<Failure, T>>.fromHandlers(
        handleData: (data, sink) {
          try {
            sink.add(Right(map(data)));
          } catch (error, stackTrace) {
            sink.add(Left(handleException(error, stackTrace)));
          }
        },
        handleError: (error, stackTrace, sink) {
          sink.add(Left(handleException(error, stackTrace)));
        },
      ),
    );
  }

  /// Convierte el texto de un `RAISE EXCEPTION` de las funciones SQL en un código.
  /// El orden importa: las reglas más específicas van primero, porque algunas
  /// palabras ("código", "cupón", "no encontrado") aparecen en varios mensajes.
  Failure _parseRpcError(String message) {
    final msg = message.toLowerCase();

    // --- Desactivar clientes ---
    if (msg.contains('solo un encargado puede desactivar')) {
      return const Failure.unauthorized(
        FailureCode.noPermissionToPerformAction,
      );
    }
    if (msg.contains('perfil de encargado no tiene sucursal')) {
      return const Failure.validation(FailureCode.managerProfileHasNoBranch);
    }
    if (msg.contains('indicar el motivo')) {
      return const Failure.validation(FailureCode.deactivationReasonRequired);
    }
    if (msg.contains('no es un cliente')) {
      return const Failure.validation(FailureCode.targetUserNotCustomer);
    }
    if (msg.contains('cliente ya está desactivado') ||
        msg.contains('cliente ya esta desactivado')) {
      return const Failure.validation(FailureCode.userAlreadyDeactivated);
    }
    if (msg.contains('no tiene pedidos en tu sucursal')) {
      return const Failure.validation(FailureCode.customerHasNoOrdersInBranch);
    }

    // --- Sesión y permisos ---
    if (msg.contains('no está autenticado') ||
        msg.contains('no esta autenticado')) {
      return const Failure.unauthorized(FailureCode.accessDenied);
    }
    if (msg.contains('cuenta está desactivada') ||
        msg.contains('cuenta esta desactivada')) {
      return const Failure.unauthorized(FailureCode.accountDeactivated);
    }
    if (msg.contains('esta sucursal no es la tuya')) {
      return const Failure.unauthorized(FailureCode.noPermissionInBranch);
    }

    // --- Sucursal y envío ---
    if (msg.contains('sucursal no está disponible') ||
        msg.contains('sucursal no esta disponible')) {
      return const Failure.validation(FailureCode.branchNotAvailable);
    }
    if (msg.contains('no tiene configurado el envío') ||
        msg.contains('no tiene configurado el envio')) {
      return const Failure.validation(FailureCode.deliveryNotAvailable);
    }

    // --- Productos y stock ---
    if (msg.contains('no tiene productos')) {
      return const Failure.validation(FailureCode.emptyOrderItems);
    }
    if (msg.contains('stock insuficiente')) {
      return const Failure.validation(FailureCode.insufficientAvailableStock);
    }
    if (msg.contains('no disponible en esta sucursal') ||
        msg.contains('producto no encontrado')) {
      return const Failure.validation(FailureCode.productNotInBranch);
    }
    if (msg.contains('no existe en esta sucursal')) {
      return const Failure.server(FailureCode.inventoryRecordNotFound);
    }

    // --- Cupones ---
    if (msg.contains('mínimo de compra') || msg.contains('minimo de compra')) {
      return const Failure.validation(FailureCode.couponMinAmountNotMet);
    }
    if (msg.contains('cupón') || msg.contains('cupon')) {
      return const Failure.validation(FailureCode.couponExpiredOrInactive);
    }

    // --- Dirección y cobertura ---
    if (msg.contains('radio de cobertura debe ser mayor')) {
      return const Failure.validation(FailureCode.invalidShippingRadius);
    }
    if (msg.contains('código postal') || msg.contains('codigo postal')) {
      return const Failure.validation(FailureCode.outsideCoverage);
    }
    if (msg.contains('fuera de la zona')) {
      return const Failure.validation(FailureCode.outsideDeliveryZone);
    }
    if (msg.contains('dirección de entrega') ||
        msg.contains('direccion de entrega') ||
        msg.contains('ubicación de entrega') ||
        msg.contains('ubicacion de entrega')) {
      return const Failure.validation(FailureCode.invalidDeliveryAddress);
    }

    // --- Cancelaciones y entrega ---
    if (msg.contains('motivo de cancelación') ||
        msg.contains('motivo de cancelacion')) {
      return const Failure.validation(FailureCode.invalidCancellationReason);
    }
    if (msg.contains('ya no se puede cancelar')) {
      return const Failure.validation(FailureCode.orderNotCancellable);
    }
    if (msg.contains('no está listo para salir a ruta') ||
        msg.contains('no esta listo para salir a ruta')) {
      return const Failure.validation(FailureCode.orderNotReadyToDepart);
    }

    if (msg.contains('código') || msg.contains('codigo')) {
      return const Failure.validation(FailureCode.incorrectDeliveryCode);
    }
    if (msg.contains('no está en camino') ||
        msg.contains('no esta en camino')) {
      return const Failure.validation(FailureCode.orderNotInTransit);
    }
    if (msg.contains('no encontrado')) {
      return const Failure.server(FailureCode.orderNotFound);
    }
    if (msg.contains('no te está asignado') ||
        msg.contains('no te esta asignado')) {
      return const Failure.unauthorized(FailureCode.orderNotAssigned);
    }
    if (msg.contains('no pertenece a tu sucursal')) {
      return const Failure.unauthorized(FailureCode.orderNotInYourBranch);
    }
    if (msg.contains('motivo de entrega fallida')) {
      return const Failure.validation(FailureCode.invalidFailureReason);
    }
    if (msg.contains('requiere un reembolso')) {
      return const Failure.validation(FailureCode.cardOrderNeedsRefund);
    }
    if (msg.contains('se confirman al acreditarse')) {
      return const Failure.validation(FailureCode.cardOrderNotConfirmable);
    }
    if (msg.contains('no está pendiente de confirmación') ||
        msg.contains('no esta pendiente de confirmacion')) {
      return const Failure.validation(FailureCode.orderNotPending);
    }
    if (msg.contains('debe estar confirmado')) {
      return const Failure.validation(FailureCode.orderNotConfirmed);
    }
    if (msg.contains('repartidor no es válido') ||
        msg.contains('repartidor no es valido')) {
      return const Failure.validation(FailureCode.invalidDriverForBranch);
    }
    return const Failure.server(FailureCode.genericError);
  }
}

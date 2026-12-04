import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/auth/domain/use_cases/delete_account_use_case.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/delete_account_cubit.dart';
import 'package:fruti_express_jahr_admin/features/auth/presentation/cubits/delete_account_state.dart';
import 'package:mocktail/mocktail.dart';

class MockDeleteAccount extends Mock implements DeleteAccountUseCase {}

void main() {
  late MockDeleteAccount deleteAccount;
  late DeleteAccountCubit cubit;

  setUp(() {
    deleteAccount = MockDeleteAccount();
    cubit = DeleteAccountCubit(deleteAccountUseCase: deleteAccount);
  });

  tearDown(() => cubit.close());

  Future<List<DeleteAccountState>> run(Future<void> Function() action) async {
    final states = <DeleteAccountState>[];
    final subscription = cubit.stream.listen(states.add);

    await action();
    await Future<void>.delayed(Duration.zero);
    await subscription.cancel();

    return states;
  }

  test('empieza en reposo', () {
    expect(cubit.state, const DeleteAccountState.idle());
  });

  test('al borrar con éxito pasa por deleting y termina en deleted', () async {
    when(() => deleteAccount()).thenReturn(TaskEither.right(unit));

    final states = await run(cubit.deleteAccount);

    expect(states, [
      const DeleteAccountState.deleting(),
      const DeleteAccountState.deleted(),
    ]);
  });

  test('con pedidos en curso muestra el mensaje y no cierra nada', () async {
    when(() => deleteAccount()).thenReturn(TaskEither.left(
      const Failure.badRequest(FailureCode.accountHasPendingOrders),
    ));

    final states = await run(cubit.deleteAccount);

    expect(states, [
      const DeleteAccountState.deleting(),
      const DeleteAccountState.error(
        'Tienes pedidos en curso. Podrás eliminar tu cuenta cuando terminen.',
      ),
    ]);
  });

  test('un fallo del servidor muestra su mensaje', () async {
    when(() => deleteAccount()).thenReturn(TaskEither.left(
      const Failure.server(FailureCode.accountDeletionFailed),
    ));

    final states = await run(cubit.deleteAccount);

    expect(states.last, const DeleteAccountState.error(
      'No pudimos eliminar tu cuenta. Intenta de nuevo en unos minutos.',
    ));
  });

  test('un segundo toque mientras se borra no lanza otra petición', () async {
    final completer = Completer<Either<Failure, Unit>>();
    when(() => deleteAccount()).thenReturn(TaskEither(() => completer.future));

    final first = cubit.deleteAccount();
    final second = cubit.deleteAccount(); // el usuario toca otra vez

    completer.complete(Right<Failure, Unit>(unit));
    await first;
    await second;

    verify(() => deleteAccount()).called(1);
  });

  test('clearError vuelve al reposo', () async {
    when(() => deleteAccount()).thenReturn(TaskEither.left(
      const Failure.server(FailureCode.accountDeletionFailed),
    ));
    await cubit.deleteAccount();

    cubit.clearError();

    expect(cubit.state, const DeleteAccountState.idle());
  });

  test('después de un error se puede volver a intentar', () async {
    when(() => deleteAccount()).thenReturn(TaskEither.left(
      const Failure.server(FailureCode.accountDeletionFailed),
    ));
    await cubit.deleteAccount();

    when(() => deleteAccount()).thenReturn(TaskEither.right(unit));
    await cubit.deleteAccount();

    expect(cubit.state, const DeleteAccountState.deleted());
  });
}
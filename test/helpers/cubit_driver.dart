import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mocktail/mocktail.dart';

/// Controla un cubit falso en pruebas de widget: fija su estado inicial y
/// permite emitir estados nuevos, como si el cubit real los hubiera emitido.
///
/// Uso: `final driver = CubitDriver(mockCubit, const MiEstado());`
/// y luego `driver.emit(MiEstado(...))` seguido de `await tester.pump()`.
class CubitDriver<S> {
  final Cubit<S> cubit;
  final StreamController<S> _controller = StreamController<S>.broadcast();
  S _state;

  CubitDriver(this.cubit, S initial) : _state = initial {
    when(() => cubit.state).thenAnswer((_) => _state);
    when(() => cubit.stream).thenAnswer((_) => _controller.stream);
    when(() => cubit.close()).thenAnswer((_) async {});
  }

  void emit(S state) {
    _state = state;
    _controller.add(state);
  }

  Future<void> dispose() => _controller.close();
}
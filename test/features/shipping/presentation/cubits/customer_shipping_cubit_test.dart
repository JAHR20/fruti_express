import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/branches/domain/entities/branch.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/get_shipping_config_use_case.dart';
import 'package:fruti_express_jahr_admin/features/shipping/presentation/cubits/customer_shipping_cubit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

class _MockBranch extends Mock implements Branch {}

void main() {
  late MockShippingRepository repository;
  late CustomerShippingCubit cubit;
  final config = buildShippingConfig();

  Branch branch(String id) {
    final value = _MockBranch();
    when(() => value.id).thenReturn(id);
    return value;
  }

  setUp(() {
    repository = MockShippingRepository();
    cubit = CustomerShippingCubit(
      getConfig: GetShippingConfigUseCase(repository),
    );
    when(() => repository.getConfig('b1'))
        .thenReturn(TaskEither.right(config));
  });

  tearDown(() => cubit.close());

  test('carga solo las sucursales con configuración', () async {
    when(() => repository.getConfig('b2')).thenReturn(TaskEither.right(null));

    await cubit.loadBranchConfigurations([branch('b1'), branch('b2')]);

    expect(cubit.state.configs, [config]);
    expect(cubit.state.isLoading, isFalse);
    expect(cubit.state.error, isNull);
  });

  test('conserva las que sí cargaron si una falla', () async {
    when(() => repository.getConfig('b2')).thenReturn(
      TaskEither.left(
        const Failure.validation(FailureCode.invalidBranchId),
      ),
    );

    await cubit.loadBranchConfigurations([branch('b1'), branch('b2')]);

    expect(cubit.state.configs, [config]);
    expect(cubit.state.error, isNotNull);
  });

  test('no hace nada sin sucursales', () async {
    await cubit.loadBranchConfigurations([]);

    verifyZeroInteractions(repository);
  });
}
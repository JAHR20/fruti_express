import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:fruti_express_jahr_admin/core/errors/failure_code.dart';
import 'package:fruti_express_jahr_admin/core/errors/failures.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/entities/shipping_config.dart';
import 'package:fruti_express_jahr_admin/features/shipping/domain/use_cases/save_shipping_config_use_case.dart';
import 'package:fruti_express_jahr_admin/features/users/domain/enums/user_role.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/mocks.dart';

void main() {
  late MockShippingRepository repository;
  late SaveShippingConfigUseCase useCase;

  setUp(() {
    repository = MockShippingRepository();
    useCase = SaveShippingConfigUseCase(repository);
  });

  save(ShippingConfig config, {UserRole role = UserRole.admin}) => useCase
      .execute(currentUser: buildUserWithRole(role), config: config)
      .run();

  test('guarda una configuración válida', () async {
    final config = buildShippingConfig();
    when(() => repository.saveConfig(config))
        .thenReturn(TaskEither.right(unit));

    expect(await save(config), right(unit));
  });

  test('rechaza a quien no es admin', () async {
    final result = await save(buildShippingConfig(), role: UserRole.manager);

    expect(
      result.getLeft().toNullable(),
      const Failure.unauthorized(FailureCode.unauthorizedAccess),
    );
    verifyZeroInteractions(repository);
  });

  test('rechaza un radio de cero', () async {
    final result = await save(buildShippingConfig(maxRadiusKm: 0));

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidShippingRadius),
    );
    verifyZeroInteractions(repository);
  });

  test('rechaza un mínimo de envío gratis negativo', () async {
    final result = await save(
      buildShippingConfig(minAmountForFreeShipping: -1),
    );

    expect(
      result.getLeft().toNullable(),
      const Failure.validation(FailureCode.invalidAmount),
    );
    verifyZeroInteractions(repository);
  });
}
import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/extensions/address_format_extension.dart';

import '../../../../helpers/fakes.dart';

void main() {
  final address = buildAddress();
  const base = 'Casa: Juárez #10, Centro, Monterrey, Nuevo León, C.P. 64000';

  test('omite interior y referencias nulos', () {
    expect(address.formattedSnapshot, base);
  });

  test('omite interior y referencias vacíos', () {
    final value = address.copyWith(interiorNumber: '', references: '');
    expect(value.formattedSnapshot, base);
  });

  test('incluye interior y referencias', () {
    final value = address.copyWith(interiorNumber: '2', references: 'Portón');
    expect(
      value.formattedSnapshot,
      'Casa: Juárez #10 Int. 2, Centro, Monterrey, Nuevo León, '
      'C.P. 64000 (Ref: Portón)',
    );
  });
}
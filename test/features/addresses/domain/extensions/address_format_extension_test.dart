import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/entities/address.dart';
import 'package:fruti_express_jahr_admin/features/addresses/domain/extensions/address_format_extension.dart';

void main() {
  final address = Address(
    id: 'a1',
    userId: 'u1',
    alias: 'Casa',
    street: 'Juárez',
    exteriorNumber: '10',
    neighborhood: 'Centro',
    zipCode: '64000',
    municipality: 'Monterrey',
    state: 'Nuevo León',
    createdAt: DateTime(2026),
    latitude: 25.68,
    longitude: -100.31,
  );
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
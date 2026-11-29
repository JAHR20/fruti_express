import 'package:flutter_test/flutter_test.dart';
import 'package:fruti_express_jahr_admin/core/utils/currency_formatter.dart';

void main() {
  group('CurrencyFormatter.format', () {
    test('convierte centavos a pesos con dos decimales', () {
      expect(CurrencyFormatter.format(1050), '\$10.50');
      expect(CurrencyFormatter.format(100), '\$1.00');
    });

    test('maneja cero y centavos sueltos', () {
      expect(CurrencyFormatter.format(0), '\$0.00');
      expect(CurrencyFormatter.format(5), '\$0.05');
    });

    test('agrupa los miles con coma', () {
      expect(CurrencyFormatter.format(123456), '\$1,234.56');
    });
  });

  group('CurrencyFormatter.doubleToCents', () {
    test('convierte pesos a centavos', () {
      expect(CurrencyFormatter.doubleToCents(10.5), 1050);
    });

    test('no pierde un centavo por errores de punto flotante', () {
      // 19.99 * 100 = 1998.9999999999998 en doubles
      expect(CurrencyFormatter.doubleToCents(19.99), 1999);
      expect(CurrencyFormatter.doubleToCents(0.1 + 0.2), 30);
    });
  });

  group('CurrencyFormatter.stringToCents', () {
    test('lee un monto con punto decimal', () {
      expect(CurrencyFormatter.stringToCents('10.50'), 1050);
      expect(CurrencyFormatter.stringToCents('12'), 1200);
    });

    test('ignora el símbolo de pesos y las comas de miles', () {
      expect(CurrencyFormatter.stringToCents('\$1,234.56'), 123456);
    });

    test('devuelve 0 si no hay un número válido', () {
      expect(CurrencyFormatter.stringToCents(''), 0);
      expect(CurrencyFormatter.stringToCents('abc'), 0);
    });
  });

  group('CurrencyFormatter.formatForInput', () {
    test('da el monto con punto y sin símbolo', () {
      expect(CurrencyFormatter.formatForInput(1050), '10.50');
      expect(CurrencyFormatter.formatForInput(7), '0.07');
    });
  });

  group('extensiones', () {
    test('int: toCurrencyFormat y toInputFormat', () {
      expect(1050.toCurrencyFormat, '\$10.50');
      expect(1050.toInputFormat, '10.50');
    });

    test('double.toCents', () {
      expect(19.99.toCents, 1999);
    });

    test('String.toCents', () {
      expect('10.5'.toCents, 1050);
    });

    test('String.toCentsOrNull devuelve null solo si está vacío', () {
      expect(''.toCentsOrNull, isNull);
      expect('   '.toCentsOrNull, isNull);
      expect('5'.toCentsOrNull, 500);
    });
  });
}
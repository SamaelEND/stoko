import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/value_objects/quantity.dart';

void main() {
  group('Quantity', () {
    test('mantiene exactitud decimal al sumar 0.1 + 0.2', () {
      final result = Quantity.parse('0.1') + Quantity.parse('0.2');

      expect(result, Quantity.parse('0.3'));
      expect(result.value, Decimal.parse('0.3'));
    });

    test('redondea valores de entrada a escala 3', () {
      final roundedUp = Quantity(Decimal.parse('1.2345'));
      final roundedDown = Quantity(Decimal.parse('1.2344'));

      expect(roundedUp, Quantity.parse('1.235'));
      expect(roundedDown, Quantity.parse('1.234'));
    });

    test('parsea coma o punto decimal y rechaza entradas inválidas', () {
      expect(Quantity.parse(' 2,5 '), Quantity.parse('2.5'));
      expect(Quantity.parse('12'), Quantity.fromInt(12));
      expect(() => Quantity.parse('   '), throwsFormatException);
      expect(() => Quantity.parse('abc'), throwsFormatException);
    });

    test('soporta resta, comparación y propiedades de signo', () {
      final two = Quantity.fromInt(2);
      final five = Quantity.fromInt(5);
      final diff = two - five;

      expect(diff.isNegative, isTrue);
      expect(diff.isPositive, isFalse);
      expect(diff.isZero, isFalse);
      expect(Quantity.zero.isZero, isTrue);
      expect(five.isPositive, isTrue);
      expect(two.compareTo(five), lessThan(0));
      expect(five.compareTo(two), greaterThan(0));
      expect(two.compareTo(Quantity.fromInt(2)), 0);
    });

    test('formatea según allowDecimals sin ceros innecesarios', () {
      expect(Quantity.parse('2.500').format(allowDecimals: true), '2.5');
      expect(Quantity.parse('0.125').format(allowDecimals: true), '0.125');
      expect(Quantity.parse('10.000').format(allowDecimals: true), '10');
      expect(Quantity.parse('10.4').format(allowDecimals: false), '10');
      expect(Quantity.parse('10.6').format(allowDecimals: false), '11');
      expect(Quantity.parse('-1.5').format(allowDecimals: true), '-1.5');
    });
  });
}

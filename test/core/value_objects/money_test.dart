import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/value_objects/money.dart';

void main() {
  group('Money', () {
    test('mantiene exactitud decimal al sumar 0.1 + 0.2', () {
      final result = Money.parse('0.1') + Money.parse('0.2');

      expect(result, Money.parse('0.30'));
      expect(result.value, Decimal.parse('0.3'));
    });

    test('redondea valores de entrada a escala 2', () {
      expect(Money(Decimal.parse('10.555')), Money.parse('10.56'));
      expect(Money(Decimal.parse('10.554')), Money.parse('10.55'));
    });

    test(
      'parsea símbolo, comas como miles y punto decimal (máx. 4 decimales)',
      () {
        expect(Money.parse(r'$1,250.50'), Money.parse('1250.50'));
        expect(Money.parse('10,000'), Money.parse('10000'));
        expect(Money.parse('20,000'), Money.parse('20000'));
        expect(Money.parse('30,000.50'), Money.parse('30000.50'));
        expect(Money.parse('1,250,000.1234'), Money.parse('1250000.12'));
        expect(Money.parse('10.5554'), Money.parse('10.56'));
        expect(Money.parse(' 0 '), Money.zero);
        expect(() => Money.parse('10.12345'), throwsFormatException);
        expect(() => Money.parse('150.5,0'), throwsFormatException);
        expect(() => Money.parse(',500'), throwsFormatException);
        expect(() => Money.parse('500,'), throwsFormatException);
        expect(() => Money.parse('1,,000'), throwsFormatException);
        expect(() => Money.parse(''), throwsFormatException);
        expect(() => Money.parse(r'$'), throwsFormatException);
        expect(() => Money.parse('invalid'), throwsFormatException);
      },
    );

    test('soporta resta, comparación y formato monetario', () {
      final diff = Money.parse('10.00') - Money.parse('25.50');

      expect(diff.isNegative, isTrue);
      expect(diff.isZero, isFalse);
      expect(diff.format(), r'-$15.50');
      expect(Money.parse('150.5').format(), r'$150.50');
      expect(Money.parse('150.5').format(symbol: 'MXN '), 'MXN 150.50');
      expect(Money.zero.isZero, isTrue);
      expect(diff.compareTo(Money.zero), lessThan(0));
    });
  });
}

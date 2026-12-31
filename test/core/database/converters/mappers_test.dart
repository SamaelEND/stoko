import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/converters/money_mapper.dart';
import 'package:stoko/core/database/converters/quantity_mapper.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';

void main() {
  group('QuantityMapper', () {
    test('convierte ida y vuelta en milésimas sin pérdida de precisión', () {
      final samples = [
        (Quantity.zero, 0),
        (Quantity.parse('0.001'), 1),
        (Quantity.parse('2.5'), 2500),
        (Quantity.parse('96'), 96000),
        (Quantity.parse('-1.234'), -1234),
        (Quantity.parse('0.1') + Quantity.parse('0.2'), 300),
      ];

      for (final (quantity, expectedInt) in samples) {
        final thousandths = QuantityMapper.toThousandths(quantity);
        expect(thousandths, expectedInt);
        expect(QuantityMapper.fromThousandths(thousandths), quantity);
      }
    });

    test('lanza RangeError cuando excede int64', () {
      final huge = Quantity(Decimal.parse('99999999999999999'));
      expect(() => QuantityMapper.toThousandths(huge), throwsRangeError);
    });
  });

  group('MoneyMapper', () {
    test('convierte ida y vuelta en centavos sin pérdida de precisión', () {
      final samples = [
        (Money.zero, 0),
        (Money.parse('0.01'), 1),
        (Money.parse('150.50'), 15050),
        (Money.parse('-45.99'), -4599),
        (Money.parse('0.10') + Money.parse('0.20'), 30),
      ];

      for (final (money, expectedCents) in samples) {
        final cents = MoneyMapper.toCents(money);
        expect(cents, expectedCents);
        expect(MoneyMapper.fromCents(cents), money);
      }
    });

    test('lanza RangeError cuando excede int64', () {
      final huge = Money(Decimal.parse('999999999999999999'));
      expect(() => MoneyMapper.toCents(huge), throwsRangeError);
    });
  });
}

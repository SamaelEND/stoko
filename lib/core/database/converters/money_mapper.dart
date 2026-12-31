import 'package:decimal/decimal.dart';

import '../../value_objects/money.dart';

/// Convierte [Money] (escala 2) a entero en centavos para SQLite.
abstract final class MoneyMapper {
  static const int factor = 100;
  static final BigInt _minInt64 = BigInt.parse('-9223372036854775808');
  static final BigInt _maxInt64 = BigInt.parse('9223372036854775807');

  static int toCents(Money money) {
    final scaled = money.value.shift(Money.scale).toBigInt();
    if (scaled < _minInt64 || scaled > _maxInt64) {
      throw RangeError('El monto excede el rango entero de 64 bits.');
    }
    return scaled.toInt();
  }

  static Money fromCents(int cents) {
    return Money(Decimal.fromInt(cents).shift(-Money.scale));
  }
}

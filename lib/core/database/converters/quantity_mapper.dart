import 'package:decimal/decimal.dart';

import '../../value_objects/quantity.dart';

/// Convierte [Quantity] (escala 3) a entero en milésimas para SQLite.
abstract final class QuantityMapper {
  static const int factor = 1000;
  static final BigInt _minInt64 = BigInt.parse('-9223372036854775808');
  static final BigInt _maxInt64 = BigInt.parse('9223372036854775807');

  static int toThousandths(Quantity quantity) {
    final scaled = quantity.value.shift(Quantity.scale).toBigInt();
    if (scaled < _minInt64 || scaled > _maxInt64) {
      throw RangeError('La cantidad excede el rango entero de 64 bits.');
    }
    return scaled.toInt();
  }

  static Quantity fromThousandths(int thousandths) {
    return Quantity(Decimal.fromInt(thousandths).shift(-Quantity.scale));
  }
}

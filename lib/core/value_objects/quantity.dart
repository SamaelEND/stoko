import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

/// Cantidad inmutable con aritmética decimal exacta a escala 3 (milésimas).
final class Quantity extends Equatable implements Comparable<Quantity> {
  const Quantity._(this.value);

  factory Quantity(Decimal raw) => Quantity._(raw.round(scale: scale));

  factory Quantity.fromInt(int value) => Quantity._(Decimal.fromInt(value));

  /// Parsea texto decimal admitiendo coma o punto como separador.
  factory Quantity.parse(String input) {
    final normalized = input.trim().replaceAll(',', '.');
    if (normalized.isEmpty) {
      throw const FormatException('La cantidad no puede estar vacía.');
    }
    final parsed = Decimal.tryParse(normalized);
    if (parsed == null) {
      throw FormatException('Cantidad inválida: $input');
    }
    return Quantity(parsed);
  }

  static const int scale = 3;
  static final Quantity zero = Quantity._(Decimal.zero);

  final Decimal value;

  bool get isNegative => value < Decimal.zero;
  bool get isZero => value == Decimal.zero;
  bool get isPositive => value > Decimal.zero;

  Quantity operator +(Quantity other) => Quantity(value + other.value);

  Quantity operator -(Quantity other) => Quantity(value - other.value);

  @override
  int compareTo(Quantity other) => value.compareTo(other.value);

  /// Formatea la cantidad evitando ceros decimales innecesarios.
  String format({required bool allowDecimals}) {
    if (!allowDecimals) {
      return value.round(scale: 0).toBigInt().toString();
    }
    if (value.isInteger) {
      return value.toBigInt().toString();
    }
    return value.toString();
  }

  @override
  List<Object?> get props => [value];

  @override
  String toString() => value.toString();
}

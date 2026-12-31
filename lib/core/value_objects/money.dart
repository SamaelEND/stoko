import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

/// Monto monetario inmutable con aritmética decimal exacta a escala 2 (centavos).
final class Money extends Equatable implements Comparable<Money> {
  const Money._(this.value);

  factory Money(Decimal raw) => Money._(raw.round(scale: scale));

  factory Money.fromInt(int value) => Money._(Decimal.fromInt(value));

  /// Parsea texto monetario admitiendo símbolo de moneda y coma decimal o de miles.
  factory Money.parse(String input) {
    var normalized = input.trim().replaceAll('\$', '').trim();
    if (normalized.isEmpty) {
      throw const FormatException('El monto no puede estar vacío.');
    }
    // Si hay punto y coma, la coma actúa como separador de miles.
    if (normalized.contains('.') && normalized.contains(',')) {
      normalized = normalized.replaceAll(',', '');
    } else if (normalized.contains(',')) {
      normalized = normalized.replaceAll(',', '.');
    }
    final parsed = Decimal.tryParse(normalized);
    if (parsed == null) {
      throw FormatException('Monto inválido: $input');
    }
    return Money(parsed);
  }

  static const int scale = 2;
  static final Money zero = Money._(Decimal.zero);

  final Decimal value;

  bool get isNegative => value < Decimal.zero;
  bool get isZero => value == Decimal.zero;

  Money operator +(Money other) => Money(value + other.value);

  Money operator -(Money other) => Money(value - other.value);

  @override
  int compareTo(Money other) => value.compareTo(other.value);

  /// Formatea siempre con 2 decimales y el signo negativo antes del símbolo.
  String format({String symbol = '\$'}) {
    final prefix = isNegative ? '-' : '';
    final absValue = isNegative ? -value : value;
    return '$prefix$symbol${absValue.toStringAsFixed(scale)}';
  }

  @override
  List<Object?> get props => [value];

  @override
  String toString() => value.toStringAsFixed(scale);
}

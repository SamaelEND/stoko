import 'package:decimal/decimal.dart';
import 'package:equatable/equatable.dart';

/// Monto monetario inmutable con aritmética decimal exacta a escala 2 (centavos).
final class Money extends Equatable implements Comparable<Money> {
  const Money._(this.value);

  factory Money(Decimal raw) => Money._(raw.round(scale: scale));

  factory Money.fromInt(int value) => Money._(Decimal.fromInt(value));

  /// Parsea texto monetario admitiendo símbolo de moneda, comas como separador
  /// de miles y punto como separador decimal (hasta 4 decimales por defecto).
  factory Money.parse(String input, {int maxDecimals = maxInputDecimals}) {
    var normalized = input.trim().replaceAll('\$', '').trim();
    if (normalized.isEmpty) {
      throw const FormatException('El monto no puede estar vacío.');
    }

    // Valida formato de comas (solo separador de miles en la parte entera).
    final dotIndex = normalized.indexOf('.');
    final integerPart = dotIndex == -1
        ? normalized
        : normalized.substring(0, dotIndex);
    final decimalPart = dotIndex == -1
        ? null
        : normalized.substring(dotIndex + 1);

    if (decimalPart != null) {
      if (decimalPart.contains('.') || decimalPart.contains(',')) {
        throw FormatException('Monto inválido: $input');
      }
      if (decimalPart.length > maxDecimals) {
        throw FormatException(
          'El monto admite como máximo $maxDecimals decimales.',
        );
      }
    }

    if (integerPart.contains(',')) {
      if (integerPart.startsWith(',') ||
          integerPart.endsWith(',') ||
          integerPart.contains(',,')) {
        throw FormatException('Monto inválido: $input');
      }
      normalized = normalized.replaceAll(',', '');
    }

    final parsed = Decimal.tryParse(normalized);
    if (parsed == null) {
      throw FormatException('Monto inválido: $input');
    }
    return Money(parsed);
  }

  static const int scale = 2;
  static const int maxInputDecimals = 4;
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

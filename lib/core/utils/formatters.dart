import 'package:intl/intl.dart';

import '../value_objects/money.dart';
import '../value_objects/quantity.dart';
import 'timezone_controller.dart';

/// Utilidades estándar de formateo de fechas (`dd/mmm/yyyy`, convertidas desde
/// UTC a la zona horaria configurada de México) y valores numéricos en español.
abstract final class Formatters {
  static final DateFormat _timeFormat = DateFormat('HH:mm');
  static final DateFormat _fileTimestampFormat = DateFormat('yyyyMMdd_HHmm');
  static const List<String> _monthNames = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];

  static String formatDate(DateTime date, {String? timezoneId}) {
    final local = toConfiguredTimezone(date, timezoneId: timezoneId);
    final day = local.day.toString().padLeft(2, '0');
    final month = _monthNames[local.month - 1];
    return '$day/$month/${local.year}';
  }

  static String formatTime(DateTime date, {String? timezoneId}) =>
      _timeFormat.format(toConfiguredTimezone(date, timezoneId: timezoneId));

  static String formatDateTime(DateTime date, {String? timezoneId}) =>
      '${formatDate(date, timezoneId: timezoneId)} ${formatTime(date, timezoneId: timezoneId)}';

  /// Sello de fecha/hora para nombres de archivos exportados (CSV, PDF, `.db`).
  static String formatFileTimestamp([DateTime? date, String? timezoneId]) =>
      _fileTimestampFormat.format(
        toConfiguredTimezone(
          (date ?? DateTime.now()).toUtc(),
          timezoneId: timezoneId,
        ),
      );

  static String formatQuantity(
    Quantity quantity, {
    required bool allowDecimals,
  }) => quantity.format(allowDecimals: allowDecimals);

  static String formatMoney(Money money, {String symbol = '\$'}) =>
      money.format(symbol: symbol);
}

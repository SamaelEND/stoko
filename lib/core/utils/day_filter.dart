import 'package:equatable/equatable.dart';

import 'formatters.dart';
import 'timezone_controller.dart';

/// Modos soportados por el filtro de fecha de un solo día.
enum DayFilterKind { all, today, yesterday, custom }

/// Filtro inmutable de un solo día calendario que evalúa fechas en la zona
/// horaria configurada del Punto de Servicio.
final class DayFilter extends Equatable {
  const DayFilter.all() : kind = DayFilterKind.all, customDate = null;

  const DayFilter.today() : kind = DayFilterKind.today, customDate = null;

  const DayFilter.yesterday()
    : kind = DayFilterKind.yesterday,
      customDate = null;

  DayFilter.custom(DateTime date)
    : kind = DayFilterKind.custom,
      customDate = DateTime(date.year, date.month, date.day);

  final DayFilterKind kind;

  /// Fecha calendario (sin hora) cuando [kind] es [DayFilterKind.custom].
  final DateTime? customDate;

  bool get isActive => kind != DayFilterKind.all;

  /// Resuelve el día calendario objetivo `(year, month, day)` en la zona horaria
  /// del punto, o `null` cuando el filtro está en [DayFilterKind.all].
  DateTime? resolveTargetDay({DateTime? now, String? timezoneId}) {
    if (kind == DayFilterKind.all) return null;
    if (kind == DayFilterKind.custom) return customDate;
    final current = toConfiguredTimezone(
      (now ?? DateTime.now()).toUtc(),
      timezoneId: timezoneId,
    );
    final baseDay = DateTime(current.year, current.month, current.day);
    return kind == DayFilterKind.today
        ? baseDay
        : DateTime(current.year, current.month, current.day - 1);
  }

  /// Verifica si [timestamp] (en UTC o local) cae dentro del día calendario
  /// seleccionado al convertirse a la zona horaria indicada.
  bool matches(DateTime timestamp, {DateTime? now, String? timezoneId}) {
    final target = resolveTargetDay(now: now, timezoneId: timezoneId);
    if (target == null) return true;
    final local = toConfiguredTimezone(timestamp, timezoneId: timezoneId);
    return local.year == target.year &&
        local.month == target.month &&
        local.day == target.day;
  }

  /// Indica si un intervalo `[start, end]` (ej. una sesión de trabajo) tiene
  /// intersección con el día calendario seleccionado.
  bool overlapsRange(
    DateTime start,
    DateTime? end, {
    DateTime? now,
    String? timezoneId,
  }) {
    final target = resolveTargetDay(now: now, timezoneId: timezoneId);
    if (target == null) return true;

    final startLocal = toConfiguredTimezone(start, timezoneId: timezoneId);
    final startDay = DateTime(
      startLocal.year,
      startLocal.month,
      startLocal.day,
    );
    if (startDay.isAfter(target)) return false;

    final effectiveEnd = end ?? (now ?? DateTime.now()).toUtc();
    final endLocal = toConfiguredTimezone(effectiveEnd, timezoneId: timezoneId);
    final endDay = DateTime(endLocal.year, endLocal.month, endLocal.day);
    return !endDay.isBefore(target);
  }

  /// Etiqueta legible en español respetando el formato estándar `dd/mmm/yyyy`.
  String formatLabel({DateTime? now, String? timezoneId}) {
    return switch (kind) {
      DayFilterKind.all => 'Todas las fechas',
      DayFilterKind.today => 'Hoy',
      DayFilterKind.yesterday => 'Ayer',
      DayFilterKind.custom => _formatCalendarDate(customDate!),
    };
  }

  static String _formatCalendarDate(DateTime date) {
    // Construye mediodía UTC para evitar corrimientos de día al formatear.
    return Formatters.formatDate(
      DateTime.utc(date.year, date.month, date.day, 12),
      timezoneId: 'UTC',
    );
  }

  @override
  List<Object?> get props => [kind, customDate];
}

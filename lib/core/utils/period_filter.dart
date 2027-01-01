import 'package:equatable/equatable.dart';

import 'formatters.dart';
import 'timezone_controller.dart';

/// Modos soportados por el filtro de período (día, semana, mes, año o rango).
enum PeriodFilterKind { all, today, thisWeek, thisMonth, thisYear, custom }

/// Filtro inmutable de período que resuelve sus límites en la zona horaria
/// configurada del Punto de Servicio (semana inicia lunes).
final class PeriodFilter extends Equatable {
  const PeriodFilter.all()
    : kind = PeriodFilterKind.all,
      customStart = null,
      customEnd = null;

  const PeriodFilter.today()
    : kind = PeriodFilterKind.today,
      customStart = null,
      customEnd = null;

  const PeriodFilter.thisWeek()
    : kind = PeriodFilterKind.thisWeek,
      customStart = null,
      customEnd = null;

  const PeriodFilter.thisMonth()
    : kind = PeriodFilterKind.thisMonth,
      customStart = null,
      customEnd = null;

  const PeriodFilter.thisYear()
    : kind = PeriodFilterKind.thisYear,
      customStart = null,
      customEnd = null;

  PeriodFilter.custom(DateTime start, DateTime end)
    : kind = PeriodFilterKind.custom,
      customStart = DateTime(start.year, start.month, start.day),
      customEnd = _endOfDay(end);

  final PeriodFilterKind kind;

  /// Fecha calendario inicial (sin hora) cuando [kind] es custom.
  final DateTime? customStart;

  /// Fecha calendario final cuando [kind] es custom (se normaliza a fin de día).
  final DateTime? customEnd;

  bool get isActive => kind != PeriodFilterKind.all;

  bool get isCustom => kind == PeriodFilterKind.custom;

  /// Resuelve el rango UTC `[from, to]` del período en la zona horaria del
  /// punto, o `null` cuando el filtro está en [PeriodFilterKind.all].
  ({DateTime from, DateTime to})? resolveRange({
    DateTime? now,
    String? timezoneId,
  }) {
    final local = toConfiguredTimezone(
      (now ?? DateTime.now()).toUtc(),
      timezoneId: timezoneId,
    );

    DateTime from;
    DateTime to;
    switch (kind) {
      case PeriodFilterKind.all:
        return null;
      case PeriodFilterKind.today:
        from = _dayStart(local);
        to = _endOfDayLocal(local);
      case PeriodFilterKind.thisWeek:
        // `weekday`: lunes = 1, domingo = 7.
        final monday = _dayStart(
          local.subtract(Duration(days: local.weekday - 1)),
        );
        from = monday;
        to = _endOfDayLocal(
          local.add(Duration(days: DateTime.sunday - local.weekday)),
        );
      case PeriodFilterKind.thisMonth:
        from = _dayStart(DateTime(local.year, local.month, 1));
        final nextMonth = local.month == 12
            ? DateTime(local.year + 1, 1, 1)
            : DateTime(local.year, local.month + 1, 1);
        to = _endOfDayLocal(nextMonth.subtract(const Duration(days: 1)));
      case PeriodFilterKind.thisYear:
        from = _dayStart(DateTime(local.year, 1, 1));
        to = _endOfDayLocal(DateTime(local.year, 12, 31));
      case PeriodFilterKind.custom:
        final rawStart = customStart!;
        final rawEnd = customEnd!;
        final start = rawEnd.isBefore(rawStart) ? rawEnd : rawStart;
        final end = rawEnd.isBefore(rawStart) ? rawStart : rawEnd;
        from = _dayStart(start);
        to = _endOfDayLocal(end);
    }

    final fromUtc = wallClockToUtc(
      from.year,
      from.month,
      from.day,
      timezoneId: timezoneId,
    );
    final toUtc = wallClockToUtc(
      to.year,
      to.month,
      to.day,
      hour: 23,
      minute: 59,
      second: 59,
      millisecond: 999,
      timezoneId: timezoneId,
    );
    return (from: fromUtc, to: toUtc);
  }

  /// Verifica si [timestamp] (UTC o local) cae dentro del período resuelto.
  bool matches(DateTime timestamp, {DateTime? now, String? timezoneId}) {
    final range = resolveRange(now: now, timezoneId: timezoneId);
    if (range == null) return true;
    final utc = timestamp.toUtc();
    return !utc.isBefore(range.from) && !utc.isAfter(range.to);
  }

  /// Etiqueta legible en español respetando el formato estándar `dd/mmm/yyyy`.
  String formatLabel({DateTime? now, String? timezoneId}) {
    return switch (kind) {
      PeriodFilterKind.all => 'Todas las fechas',
      PeriodFilterKind.today => 'Hoy',
      PeriodFilterKind.thisWeek => 'Esta semana',
      PeriodFilterKind.thisMonth => 'Este mes',
      PeriodFilterKind.thisYear => 'Este año',
      PeriodFilterKind.custom =>
        '${_formatCalendarDate(customStart!)} – ${_formatCalendarDate(customEnd!)}',
    };
  }

  static DateTime _dayStart(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static DateTime _endOfDayLocal(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

  static DateTime _endOfDay(DateTime date) =>
      DateTime(date.year, date.month, date.day, 23, 59, 59, 999);

  static String _formatCalendarDate(DateTime date) {
    // Construye mediodía UTC para evitar corrimientos de día al formatear.
    return Formatters.formatDate(
      DateTime.utc(date.year, date.month, date.day, 12),
      timezoneId: 'UTC',
    );
  }

  @override
  List<Object?> get props => [kind, customStart, customEnd];
}

import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/utils/period_filter.dart';

void main() {
  const timezoneId = 'America/Merida'; // UTC-6 sin horario de verano.

  // Miércoles 11 de marzo 2026, 09:30 hora local (15:30 UTC).
  final now = DateTime.utc(2026, 3, 11, 15, 30);

  group('PeriodFilter.resolveRange', () {
    test('all devuelve null', () {
      expect(
        const PeriodFilter.all().resolveRange(now: now, timezoneId: timezoneId),
        isNull,
      );
    });

    test('today cubre el día calendario en la zona del punto', () {
      final range = const PeriodFilter.today().resolveRange(
        now: now,
        timezoneId: timezoneId,
      )!;
      expect(range.from, DateTime.utc(2026, 3, 11, 6));
      expect(range.to, DateTime.utc(2026, 3, 12, 5, 59, 59, 999));
    });

    test('thisWeek inicia lunes y termina domingo', () {
      final range = const PeriodFilter.thisWeek().resolveRange(
        now: now,
        timezoneId: timezoneId,
      )!;
      expect(range.from, DateTime.utc(2026, 3, 9, 6));
      expect(range.to, DateTime.utc(2026, 3, 16, 5, 59, 59, 999));
    });

    test('thisWeek en domingo agrupa la semana que inició el lunes previo', () {
      final sunday = DateTime.utc(2026, 3, 15, 18);
      final range = const PeriodFilter.thisWeek().resolveRange(
        now: sunday,
        timezoneId: timezoneId,
      )!;
      expect(range.from, DateTime.utc(2026, 3, 9, 6));
      expect(range.to, DateTime.utc(2026, 3, 16, 5, 59, 59, 999));
    });

    test('thisMonth cubre del día 1 al último del mes', () {
      final range = const PeriodFilter.thisMonth().resolveRange(
        now: now,
        timezoneId: timezoneId,
      )!;
      expect(range.from, DateTime.utc(2026, 3, 1, 6));
      expect(range.to, DateTime.utc(2026, 4, 1, 5, 59, 59, 999));
    });

    test('thisMonth en diciembre cruza al siguiente año', () {
      final december = DateTime.utc(2026, 12, 15, 18);
      final range = const PeriodFilter.thisMonth().resolveRange(
        now: december,
        timezoneId: timezoneId,
      )!;
      expect(range.from, DateTime.utc(2026, 12, 1, 6));
      expect(range.to, DateTime.utc(2027, 1, 1, 5, 59, 59, 999));
    });

    test('thisYear cubre del 1 de enero al 31 de diciembre', () {
      final range = const PeriodFilter.thisYear().resolveRange(
        now: now,
        timezoneId: timezoneId,
      )!;
      expect(range.from, DateTime.utc(2026, 1, 1, 6));
      expect(range.to, DateTime.utc(2027, 1, 1, 5, 59, 59, 999));
    });

    test('custom cubre el rango inclusivo de fechas', () {
      final filter = PeriodFilter.custom(
        DateTime(2026, 3, 5),
        DateTime(2026, 3, 10),
      );
      final range = filter.resolveRange(now: now, timezoneId: timezoneId)!;
      expect(range.from, DateTime.utc(2026, 3, 5, 6));
      expect(range.to, DateTime.utc(2026, 3, 11, 5, 59, 59, 999));
    });

    test('custom normaliza un rango invertido', () {
      final filter = PeriodFilter.custom(
        DateTime(2026, 3, 10),
        DateTime(2026, 3, 5),
      );
      final range = filter.resolveRange(now: now, timezoneId: timezoneId)!;
      expect(range.from, DateTime.utc(2026, 3, 5, 6));
      expect(range.to, DateTime.utc(2026, 3, 11, 5, 59, 59, 999));
    });
  });

  group('PeriodFilter.matches', () {
    test('el límite local de medianoche respeta la zona del punto', () {
      // 2026-03-10 23:30 hora local (05:30 UTC del 11) NO es hoy (11).
      final previousDayNight = DateTime.utc(2026, 3, 11, 5, 30);
      expect(
        const PeriodFilter.today().matches(
          previousDayNight,
          now: now,
          timezoneId: timezoneId,
        ),
        isFalse,
      );
      // 2026-03-11 00:10 hora local (06:10 UTC) SÍ es hoy.
      final earlyMorning = DateTime.utc(2026, 3, 11, 6, 10);
      expect(
        const PeriodFilter.today().matches(
          earlyMorning,
          now: now,
          timezoneId: timezoneId,
        ),
        isTrue,
      );
    });

    test('all acepta cualquier fecha', () {
      expect(
        const PeriodFilter.all().matches(
          DateTime.utc(2020, 1, 1),
          now: now,
          timezoneId: timezoneId,
        ),
        isTrue,
      );
    });
  });

  group('PeriodFilter.formatLabel', () {
    test('etiquetas en español por tipo de período', () {
      expect(const PeriodFilter.all().formatLabel(), 'Todas las fechas');
      expect(const PeriodFilter.today().formatLabel(), 'Hoy');
      expect(const PeriodFilter.thisWeek().formatLabel(), 'Esta semana');
      expect(const PeriodFilter.thisMonth().formatLabel(), 'Este mes');
      expect(const PeriodFilter.thisYear().formatLabel(), 'Este año');
      expect(
        PeriodFilter.custom(
          DateTime(2026, 3, 5),
          DateTime(2026, 3, 10),
        ).formatLabel(),
        '05/mar/2026 – 10/mar/2026',
      );
    });
  });
}

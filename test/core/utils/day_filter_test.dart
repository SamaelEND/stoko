import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/utils/day_filter.dart';

void main() {
  group('DayFilter', () {
    // 2026-12-30 23:00 hora Mérida (UTC-6) = 2026-12-31 05:00 UTC.
    final nowUtc = DateTime.utc(2026, 12, 31, 5, 0);
    const tz = 'America/Merida';

    test('all coincide con cualquier fecha', () {
      const filter = DayFilter.all();
      expect(filter.isActive, isFalse);
      expect(filter.matches(DateTime.utc(2020, 1, 1), timezoneId: tz), isTrue);
      expect(filter.formatLabel(timezoneId: tz), 'Todas las fechas');
    });

    test('today y yesterday respetan la zona horaria del punto', () {
      const today = DayFilter.today();
      const yesterday = DayFilter.yesterday();

      // 2026-12-30 23:30 en Mérida (UTC-6) sigue siendo "Hoy" (30/dic).
      final sameDayLateUtc = DateTime.utc(2026, 12, 31, 5, 30);
      // 2026-12-29 22:00 en Mérida (UTC-6) = 2026-12-30 04:00 UTC ("Ayer").
      final prevDayLateUtc = DateTime.utc(2026, 12, 30, 4, 0);

      expect(
        today.matches(sameDayLateUtc, now: nowUtc, timezoneId: tz),
        isTrue,
      );
      expect(
        today.matches(prevDayLateUtc, now: nowUtc, timezoneId: tz),
        isFalse,
      );
      expect(
        yesterday.matches(prevDayLateUtc, now: nowUtc, timezoneId: tz),
        isTrue,
      );
      expect(
        yesterday.matches(sameDayLateUtc, now: nowUtc, timezoneId: tz),
        isFalse,
      );
    });

    test('custom formatea dd/mmm/yyyy y detecta intersección con sesiones', () {
      final filter = DayFilter.custom(DateTime(2026, 12, 28));
      expect(filter.isActive, isTrue);
      expect(filter.formatLabel(timezoneId: tz), '28/dic/2026');

      // Sesión que empezó el 27/dic 22:00 Mérida y cerró el 28/dic 02:00 Mérida.
      final sessionStartUtc = DateTime.utc(2026, 12, 28, 4, 0);
      final sessionEndUtc = DateTime.utc(2026, 12, 28, 8, 0);
      expect(
        filter.overlapsRange(
          sessionStartUtc,
          sessionEndUtc,
          now: nowUtc,
          timezoneId: tz,
        ),
        isTrue,
      );

      // Sesión del 26/dic completa no intersecta con 28/dic.
      expect(
        filter.overlapsRange(
          DateTime.utc(2026, 12, 26, 15, 0),
          DateTime.utc(2026, 12, 26, 23, 0),
          now: nowUtc,
          timezoneId: tz,
        ),
        isFalse,
      );
    });
  });
}

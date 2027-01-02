import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/utils/formatters.dart';
import 'package:stoko/core/utils/timezone_controller.dart';
import 'package:stoko/features/service_points/domain/entities/work_session.dart';
import 'package:stoko/features/service_points/presentation/widgets/work_session_filter_section.dart';

void main() {
  setUp(() {
    ensureTimezonesInitialized();
    setActivePointTimezone(kDefaultMexicoTimezone);
  });

  test('convierte fechas UTC exactamente a cada zona horaria de México', () {
    final utc = DateTime.utc(2026, 12, 30, 18, 15);

    expect(
      Formatters.formatDateTime(utc, timezoneId: 'America/Merida'),
      '30/dic/2026 12:15',
    );
    expect(
      Formatters.formatDateTime(utc, timezoneId: 'America/Cancun'),
      '30/dic/2026 13:15',
    );
    expect(
      Formatters.formatDateTime(utc, timezoneId: 'America/Tijuana'),
      '30/dic/2026 10:15',
    );
    expect(
      Formatters.formatDate(utc, timezoneId: 'America/Merida'),
      '30/dic/2026',
    );
    expect(
      Formatters.formatFileTimestamp(utc, 'America/Merida'),
      '20261230_1215',
    );
  });

  test('formatWorkSessionLabel omite descripción y usa mes en texto con cierre o Abierta', () {
    final openSession = WorkSession(
      id: '1',
      servicePointId: '1',
      description: 'Turno mañana muy largo',
      openedAt: DateTime.utc(2026, 1, 5, 14, 30),
    );
    final closedSession = WorkSession(
      id: '2',
      servicePointId: '1',
      description: 'Turno noche',
      openedAt: DateTime.utc(2026, 12, 30, 18, 15),
      closedAt: DateTime.utc(2026, 12, 30, 22, 45),
    );

    expect(
      formatWorkSessionLabel(openSession, timezoneId: 'America/Merida'),
      '05/ene/2026 08:30 · Abierta',
    );
    expect(
      formatWorkSessionLabel(closedSession, timezoneId: 'America/Merida'),
      '30/dic/2026 12:15 – 16:45',
    );
  });

  test('sincroniza appTimezone con la zona del punto de servicio activo', () {
    expect(appTimezone.value, 'America/Merida');

    setActivePointTimezone('America/Cancun');
    expect(appTimezone.value, 'America/Cancun');

    setActivePointTimezone(null);
    expect(appTimezone.value, kDefaultMexicoTimezone);
  });

  test('filtra zonas horarias sin importar acentos ni coincidencia exacta', () {
    expect(matchesMexicoTimezone('America/Merida', 'merida'), isTrue);
    expect(matchesMexicoTimezone('America/Merida', 'Mérida'), isTrue);
    expect(matchesMexicoTimezone('America/Merida', 'yucatan'), isTrue);
    expect(matchesMexicoTimezone('America/Merida', 'peninsula yuc'), isTrue);
    expect(matchesMexicoTimezone('America/Cancun', 'cancun'), isTrue);
    expect(matchesMexicoTimezone('America/Mexico_City', 'cdmx'), isTrue);
    expect(matchesMexicoTimezone('America/Merida', 'tijuana'), isFalse);
  });
}

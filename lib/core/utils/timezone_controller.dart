import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:timezone/data/latest_10y.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Zona horaria IANA predeterminada para México (Península / Yucatán).
const String kDefaultMexicoTimezone = 'America/Merida';

/// Lista curada de zonas horarias IANA de México.
const List<String> kMexicoTimezones = [
  'America/Merida',
  'America/Mexico_City',
  'America/Cancun',
  'America/Monterrey',
  'America/Mazatlan',
  'America/Chihuahua',
  'America/Hermosillo',
  'America/Tijuana',
  'America/Ciudad_Juarez',
  'America/Matamoros',
  'America/Bahia_Banderas',
];

/// Notificador global sincronizado con la zona horaria del Punto de Servicio activo.
final ValueNotifier<String> appTimezone = ValueNotifier<String>(
  kDefaultMexicoTimezone,
);

bool _tzInitialized = false;

/// Inicializa la base de datos IANA de `timezone` de forma idempotente (100% offline).
void ensureTimezonesInitialized() {
  if (_tzInitialized) return;
  tzdata.initializeTimeZones();
  _tzInitialized = true;
}

/// Sincroniza la zona horaria activa con la del Punto de Servicio actualmente en uso.
void setActivePointTimezone(String? ianaId) {
  ensureTimezonesInitialized();
  final normalized = ianaId?.trim();
  final target = (normalized != null && normalized.isNotEmpty)
      ? normalized
      : kDefaultMexicoTimezone;
  if (appTimezone.value != target) {
    appTimezone.value = target;
  }
}

/// Detecta una zona horaria de México acorde a la ubicación/offset actual del dispositivo,
/// con respaldo predeterminado en Península de Yucatán (`America/Merida`).
String detectDefaultMexicoTimezone() {
  try {
    final envTz = Platform.environment['TZ']?.trim();
    if (envTz != null && kMexicoTimezones.contains(envTz)) {
      return envTz;
    }
  } catch (_) {
    // Entornos sin acceso a variables de entorno usan el respaldo por offset.
  }

  final offsetHours = DateTime.now().timeZoneOffset.inHours;
  return switch (offsetHours) {
    -5 => 'America/Cancun',
    -6 => 'America/Merida',
    -7 => 'America/Mazatlan',
    -8 => 'America/Tijuana',
    _ => kDefaultMexicoTimezone,
  };
}

/// Convierte cualquier [DateTime] (almacenado en UTC) a la hora exacta en la
/// zona horaria del Punto de Servicio indicado o activo.
DateTime toConfiguredTimezone(DateTime dateTime, {String? timezoneId}) {
  ensureTimezonesInitialized();
  final targetId = timezoneId ?? appTimezone.value;
  try {
    final location = tz.getLocation(targetId);
    return tz.TZDateTime.from(dateTime.toUtc(), location);
  } catch (_) {
    return dateTime.toLocal();
  }
}

/// Convierte componentes de fecha/hora "de pared" (reloj local del Punto de
/// Servicio) a su instante exacto en UTC. Útil para calcular límites de
/// períodos (día, semana, mes, año) en la zona horaria correcta.
DateTime wallClockToUtc(
  int year,
  int month,
  int day, {
  int hour = 0,
  int minute = 0,
  int second = 0,
  int millisecond = 0,
  String? timezoneId,
}) {
  ensureTimezonesInitialized();
  final targetId = timezoneId ?? appTimezone.value;
  try {
    final location = tz.getLocation(targetId);
    return tz.TZDateTime(
      location,
      year,
      month,
      day,
      hour,
      minute,
      second,
      millisecond,
    ).toUtc();
  } catch (_) {
    return DateTime(
      year,
      month,
      day,
      hour,
      minute,
      second,
      millisecond,
    ).toUtc();
  }
}

/// Etiqueta legible en español para mostrar cada zona horaria IANA en la UI.
String formatTimezoneLabel(String ianaId) => switch (ianaId) {
  'America/Merida' => 'Península (Mérida / Yucatán / Campeche)',
  'America/Mexico_City' => 'Centro de México (CDMX)',
  'America/Cancun' => 'Quintana Roo (Cancún)',
  'America/Monterrey' => 'Noreste (Monterrey / Nuevo León)',
  'America/Mazatlan' => 'Pacífico Sur (Mazatlán / Sinaloa)',
  'America/Chihuahua' => 'Frontera Centro (Chihuahua)',
  'America/Hermosillo' => 'Sonora (Hermosillo)',
  'America/Tijuana' => 'Frontera Pacífico (Tijuana / BC)',
  'America/Ciudad_Juarez' => 'Frontera (Cd. Juárez)',
  'America/Matamoros' => 'Frontera (Matamoros / Tamaulipas)',
  'America/Bahia_Banderas' => 'Bahía de Banderas (Nayarit)',
  _ => ianaId.replaceAll('/', ' - ').replaceAll('_', ' '),
};

/// Normaliza texto removiendo acentos/diacríticos y pasando a minúsculas.
String normalizeTimezoneSearch(String raw) {
  const accents = {
    'á': 'a',
    'à': 'a',
    'ä': 'a',
    'â': 'a',
    'é': 'e',
    'è': 'e',
    'ë': 'e',
    'ê': 'e',
    'í': 'i',
    'ì': 'i',
    'ï': 'i',
    'î': 'i',
    'ó': 'o',
    'ò': 'o',
    'ö': 'o',
    'ô': 'o',
    'ú': 'u',
    'ù': 'u',
    'ü': 'u',
    'û': 'u',
    'ñ': 'n',
  };
  final lower = raw.trim().toLowerCase();
  final buffer = StringBuffer();
  for (var i = 0; i < lower.length; i++) {
    final ch = lower[i];
    buffer.write(accents[ch] ?? ch);
  }
  return buffer.toString();
}

/// Verifica si una zona horaria coincide parcialmente (sin acentos ni orden exacto)
/// con el texto escrito por el usuario (ej. `"merida"`, `"yucatan"`, `"cdmx"`).
bool matchesMexicoTimezone(String ianaId, String query) {
  final normalizedQuery = normalizeTimezoneSearch(query);
  if (normalizedQuery.isEmpty) return true;
  final haystack = normalizeTimezoneSearch(
    '${formatTimezoneLabel(ianaId)} $ianaId',
  );
  final tokens = normalizedQuery
      .split(RegExp(r'\s+'))
      .where((t) => t.isNotEmpty);
  return tokens.every(haystack.contains);
}

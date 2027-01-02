import 'dart:math';

/// Generador de UUID versión 7 (RFC 9562) 100% offline y monotónico en Dart puro.
///
/// Estructura de 128 bits:
/// - 48 bits: timestamp Unix en milisegundos (ordenable cronológicamente).
/// - 4 bits: versión (`0111` = 7).
/// - 12 bits: secuencia monotónica intra-milisegundo (`rand_a`).
/// - 2 bits: variante RFC 9562 (`10`).
/// - 62 bits: aleatoriedad criptográfica (`rand_b`).
abstract final class UuidV7 {
  static final Random _random = Random.secure();
  static int _lastTimestampMs = -1;
  static int _sequence = 0;

  /// Genera un nuevo UUID v7 en formato canónico minúsculas (`8-4-4-4-12`).
  static String generate() {
    var nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    if (nowMs <= _lastTimestampMs) {
      // Mantiene monotonicidad estricta si varias llamadas ocurren en el mismo ms
      // o si el reloj retrocede ligeramente.
      _sequence = (_sequence + 1) & 0x0FFF;
      if (_sequence == 0) {
        nowMs = _lastTimestampMs + 1;
      } else {
        nowMs = _lastTimestampMs;
      }
    } else {
      _sequence = _random.nextInt(0x1000);
    }
    _lastTimestampMs = nowMs;

    final bytes = List<int>.filled(16, 0);

    // 48 bits de timestamp Unix en milisegundos (big-endian).
    bytes[0] = (nowMs >> 40) & 0xFF;
    bytes[1] = (nowMs >> 32) & 0xFF;
    bytes[2] = (nowMs >> 24) & 0xFF;
    bytes[3] = (nowMs >> 16) & 0xFF;
    bytes[4] = (nowMs >> 8) & 0xFF;
    bytes[5] = nowMs & 0xFF;

    // 4 bits de versión (7) + 12 bits de secuencia monotónica.
    bytes[6] = 0x70 | ((_sequence >> 8) & 0x0F);
    bytes[7] = _sequence & 0xFF;

    // 2 bits de variante (10xx) + 62 bits aleatorios.
    bytes[8] = 0x80 | _random.nextInt(0x40);
    for (var i = 9; i < 16; i++) {
      bytes[i] = _random.nextInt(256);
    }

    return _format(bytes);
  }

  /// Valida si [value] cumple el formato canónico UUID v7.
  static bool isValid(String value) {
    return _uuidV7Regex.hasMatch(value);
  }

  static final RegExp _uuidV7Regex = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  static String _format(List<int> bytes) {
    final buffer = StringBuffer();
    for (var i = 0; i < 16; i++) {
      if (i == 4 || i == 6 || i == 8 || i == 10) {
        buffer.write('-');
      }
      buffer.write(bytes[i].toRadixString(16).padLeft(2, '0'));
    }
    return buffer.toString();
  }
}

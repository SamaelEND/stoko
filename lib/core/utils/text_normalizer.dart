/// Utilidades puras de normalización de texto (Title Case en español).
abstract final class TextNormalizer {
  /// Convierte un texto a **Title Case** (primera letra de cada palabra en
  /// mayúscula, colapsando espacios repetidos y recortando extremos):
  /// - Capitaliza al inicio y después de espacios o guiones (`coca-cola` → `Coca-Cola`).
  /// - Respeta sufijos de unidades pegados a dígitos (`600ml`, `2kg`, `1lt`).
  /// - Soporta caracteres con acento y `ñ` en español (`á → Á`, `ñ → Ñ`).
  static String toTitleCase(String raw) {
    final collapsed = raw.trim().replaceAll(RegExp(r'\s+'), ' ');
    if (collapsed.isEmpty) return '';

    final buffer = StringBuffer();
    var capitalizeNext = true;

    for (final rune in collapsed.runes) {
      final char = String.fromCharCode(rune);
      if (char == ' ' || char == '-') {
        buffer.write(char);
        capitalizeNext = true;
      } else if (_isDigit(rune)) {
        buffer.write(char);
        // Letras inmediatamente después de dígitos (ej. 600ml, 2kg) no se capitalizan.
        capitalizeNext = false;
      } else if (capitalizeNext) {
        buffer.write(char.toUpperCase());
        capitalizeNext = false;
      } else {
        buffer.write(char.toLowerCase());
      }
    }

    return buffer.toString();
  }

  /// Normaliza un campo opcional a Title Case o devuelve `null` si queda vacío.
  static String? toTitleCaseOrNull(String? raw) {
    if (raw == null) return null;
    final normalized = toTitleCase(raw);
    return normalized.isEmpty ? null : normalized;
  }

  static bool _isDigit(int rune) => rune >= 0x30 && rune <= 0x39;
}

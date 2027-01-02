/// Utilidad pura de dominio para normalizar y generar códigos incrementales de categorías (ej. `REF-001`).
abstract final class CategoryCodeGenerator {
  static const Map<String, String> _diacritics = {
    'Á': 'A',
    'À': 'A',
    'Â': 'A',
    'Ä': 'A',
    'É': 'E',
    'È': 'E',
    'Ê': 'E',
    'Ë': 'E',
    'Í': 'I',
    'Ì': 'I',
    'Î': 'I',
    'Ï': 'I',
    'Ó': 'O',
    'Ò': 'O',
    'Ô': 'O',
    'Ö': 'O',
    'Ú': 'U',
    'Ù': 'U',
    'Û': 'U',
    'Ü': 'U',
    'Ñ': 'N',
  };

  /// Normaliza un código eliminando espacios laterales y convirtiendo a mayúsculas.
  static String normalize(String input) => input.trim().toUpperCase();

  /// Si el usuario ingresó solo letras sin número al final (ej. `BEB` o `BEB-`),
  /// anexa automáticamente `-${formatSequence(sequenceNumber)}`.
  static String ensureTrailingSequence(String rawCode, int sequenceNumber) {
    final normalized = normalize(rawCode);
    if (normalized.isEmpty) return formatSequence(sequenceNumber);
    if (RegExp(r'\d+$').hasMatch(normalized)) {
      return normalized;
    }
    final trimmedPrefix = normalized.replaceAll(RegExp(r'-+$'), '');
    if (trimmedPrefix.isEmpty) {
      return formatSequence(sequenceNumber);
    }
    return '$trimmedPrefix-${formatSequence(sequenceNumber)}';
  }

  /// Formatea el número incremental con al menos 3 dígitos (`1` -> `001`).
  static String formatSequence(int sequenceNumber) {
    final safe = sequenceNumber < 1 ? 1 : sequenceNumber;
    return safe.toString().padLeft(3, '0');
  }

  /// Extrae el prefijo de hasta [length] letras/dígitos ASCII en mayúsculas del nombre.
  static String extractPrefix(String categoryName, {int length = 3}) {
    final upper = categoryName.trim().toUpperCase();
    final buffer = StringBuffer();
    for (final rune in upper.runes) {
      final char = String.fromCharCode(rune);
      final clean = _diacritics[char] ?? char;
      final isAsciiAlphaNum = RegExp(r'^[A-Z0-9]$').hasMatch(clean);
      if (isAsciiAlphaNum) {
        buffer.write(clean);
        if (buffer.length == length) break;
      }
    }
    return buffer.toString();
  }

  /// Calcula el siguiente número incremental global a partir de los códigos en base de datos.
  static int nextGlobalSequence(Iterable<String> existingCodes) {
    final suffixPattern = RegExp(r'(\d+)$');
    var maxNumber = 0;

    for (final rawCode in existingCodes) {
      final match = suffixPattern.firstMatch(normalize(rawCode));
      if (match == null) continue;
      final number = int.tryParse(match.group(1)!);
      if (number != null && number > maxNumber) {
        maxNumber = number;
      }
    }
    return maxNumber + 1;
  }

  /// Sugiere el código en vivo mientras el usuario escribe:
  /// - Sin nombre: devuelve solo el número incremental (`001`).
  /// - Con nombre: antepone 3 letras + `-` (`REF-001`).
  /// - Si ese código ya existe: intenta con 4 letras (`REFR-001`).
  /// - Si aún existe: marca `hasCollision = true` para avisar al usuario.
  static ({String code, bool hasCollision}) suggestCode({
    required String categoryName,
    required int sequenceNumber,
    required Iterable<String> existingCodes,
  }) {
    final normalizedExisting = existingCodes.map(normalize).toSet();
    final seq = formatSequence(sequenceNumber);
    final prefix3 = extractPrefix(categoryName, length: 3);

    if (prefix3.isEmpty) {
      return (code: seq, hasCollision: false);
    }

    final candidate3 = '$prefix3-$seq';
    if (!normalizedExisting.contains(candidate3)) {
      return (code: candidate3, hasCollision: false);
    }

    final prefix4 = extractPrefix(categoryName, length: 4);
    final candidate4 = '$prefix4-$seq';
    if (prefix4.length > prefix3.length &&
        !normalizedExisting.contains(candidate4)) {
      return (code: candidate4, hasCollision: false);
    }

    return (code: candidate4, hasCollision: true);
  }

  /// Genera un código incremental único (usado en migración v1 -> v2 y fallback).
  static String nextIncrementalCode({
    required String categoryName,
    required Iterable<String> existingCodes,
  }) {
    final normalizedExisting = existingCodes.map(normalize).toSet();
    var sequence = nextGlobalSequence(normalizedExisting);
    var suggestion = suggestCode(
      categoryName: categoryName,
      sequenceNumber: sequence,
      existingCodes: normalizedExisting,
    );
    while (suggestion.hasCollision) {
      sequence += 1;
      suggestion = suggestCode(
        categoryName: categoryName,
        sequenceNumber: sequence,
        existingCodes: normalizedExisting,
      );
    }
    return suggestion.code;
  }
}

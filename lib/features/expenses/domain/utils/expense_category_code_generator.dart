import '../../../inventory/domain/utils/category_code_generator.dart';

/// Reglas de código para categorías de gasto (`<PREFIJO>-NNN`, ej. `INS-001`).
/// Reutiliza el generador de categorías de producto y resuelve colisiones.
abstract final class ExpenseCategoryCodeGenerator {
  static String normalize(String input) =>
      CategoryCodeGenerator.normalize(input);

  static int nextGlobalSequence(Iterable<String> existingCodes) =>
      CategoryCodeGenerator.nextGlobalSequence(existingCodes);

  static String formatSequence(int sequenceNumber) =>
      CategoryCodeGenerator.formatSequence(sequenceNumber);

  static ({String code, bool hasCollision}) suggestCode({
    required String name,
    required int sequenceNumber,
    required Iterable<String> existingCodes,
  }) {
    return CategoryCodeGenerator.suggestCode(
      categoryName: name,
      sequenceNumber: sequenceNumber,
      existingCodes: existingCodes,
    );
  }

  /// Resuelve el código final a guardar o `null` si hay colisión sin resolver.
  /// - Vacío: sugiere `<3 letras>-NNN` desde el nombre.
  /// - Sin número final: anexa el siguiente incremental.
  /// - Colisión con el prefijo automático: intenta con 4 letras.
  static String? resolveCode({
    required String name,
    required String providedCode,
    required int nextSequence,
    required Set<String> existingCodes,
  }) {
    final normalizedProvided = normalize(providedCode);
    if (normalizedProvided.isEmpty) {
      final suggestion = suggestCode(
        name: name,
        sequenceNumber: nextSequence,
        existingCodes: existingCodes,
      );
      return suggestion.hasCollision ? null : suggestion.code;
    }

    final withSequence = CategoryCodeGenerator.ensureTrailingSequence(
      normalizedProvided,
      nextSequence,
    );
    if (!existingCodes.contains(withSequence)) {
      return withSequence;
    }

    final prefix3 = CategoryCodeGenerator.extractPrefix(name, length: 3);
    final suffixMatch = RegExp(r'-(\d+)$').firstMatch(withSequence);
    final matchesAutoPrefix3 =
        suffixMatch != null &&
        prefix3.isNotEmpty &&
        withSequence == '$prefix3-${suffixMatch.group(1)}';
    if (!matchesAutoPrefix3) return null;

    final seq = int.tryParse(suffixMatch.group(1)!) ?? nextSequence;
    final fallback = suggestCode(
      name: name,
      sequenceNumber: seq,
      existingCodes: existingCodes,
    );
    return fallback.hasCollision ? null : fallback.code;
  }
}

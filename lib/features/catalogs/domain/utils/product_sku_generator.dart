import 'category_code_generator.dart';

/// Utilidad pura de dominio para generar y normalizar SKUs incrementales de productos
/// tomando entre 1 y 4 letras del nombre (ej. `Pan` -> `PAN-001`, `Té` -> `TE-001`, `Coca-Cola 600ml` -> `COCA-001`).
abstract final class ProductSkuGenerator {
  static String normalize(String input) =>
      CategoryCodeGenerator.normalize(input);

  static String formatSequence(int sequenceNumber) =>
      CategoryCodeGenerator.formatSequence(sequenceNumber);

  static int nextGlobalSequence(Iterable<String> existingSkus) =>
      CategoryCodeGenerator.nextGlobalSequence(existingSkus);

  static String ensureTrailingSequence(String rawSku, int sequenceNumber) =>
      CategoryCodeGenerator.ensureTrailingSequence(rawSku, sequenceNumber);

  /// Extrae entre 1 y 4 letras ASCII (sin acentos) del nombre del producto.
  /// Si no hay letras (ej. solo dígitos), intenta dígitos o usa `PRD`.
  static String extractPrefix(String productName) {
    final lettersOnly = productName.replaceAll(
      RegExp(r'[^A-Za-zÁÉÍÓÚÜÑáéíóúüñ]'),
      '',
    );
    final prefix = CategoryCodeGenerator.extractPrefix(lettersOnly, length: 4);
    if (prefix.isNotEmpty) return prefix;

    final alphaNum = CategoryCodeGenerator.extractPrefix(
      productName,
      length: 4,
    );
    return alphaNum.isNotEmpty ? alphaNum : 'PRD';
  }

  /// Sugiere el SKU en vivo mientras el usuario escribe el nombre del producto:
  /// - Sin nombre: devuelve el número incremental (`001`).
  /// - Con nombre: antepone de 1 a 4 letras + `-` (`PAN-001`, `TE-001`, `COCA-001`).
  static ({String sku, bool hasCollision}) suggestSku({
    required String productName,
    required int sequenceNumber,
    required Iterable<String> existingSkus,
  }) {
    final normalizedExisting = existingSkus.map(normalize).toSet();
    final seq = formatSequence(sequenceNumber);
    if (productName.trim().isEmpty) {
      return (sku: seq, hasCollision: false);
    }
    final prefix = extractPrefix(productName);
    final candidate = '$prefix-$seq';
    return (
      sku: candidate,
      hasCollision: normalizedExisting.contains(candidate),
    );
  }

  /// Genera un SKU incremental único (usado en migración v4 -> v5 y fallback).
  static String nextIncrementalSku({
    required String productName,
    required Iterable<String> existingSkus,
  }) {
    final normalizedExisting = existingSkus.map(normalize).toSet();
    var sequence = nextGlobalSequence(normalizedExisting);
    var suggestion = suggestSku(
      productName: productName,
      sequenceNumber: sequence,
      existingSkus: normalizedExisting,
    );
    while (suggestion.hasCollision) {
      sequence += 1;
      suggestion = suggestSku(
        productName: productName,
        sequenceNumber: sequence,
        existingSkus: normalizedExisting,
      );
    }
    return suggestion.sku;
  }

  /// Búsqueda multi-palabra (tokens separados por espacio) sobre SKU, nombre, categoría o unidad.
  /// Todas las palabras escritas deben aparecer en al menos uno de los campos.
  static bool matchesSearchTokens(String query, Iterable<String?> fields) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return true;
    final tokens = trimmed
        .split(RegExp(r'\s+'))
        .where((token) => token.isNotEmpty);
    final haystack = fields
        .whereType<String>()
        .map((f) => f.toLowerCase())
        .join(' ');
    return tokens.every(haystack.contains);
  }
}

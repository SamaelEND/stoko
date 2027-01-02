import 'category_code_generator.dart';

/// Utilidad pura de dominio para generar y normalizar SKUs incrementales de productos
/// tomando hasta 3 letras por palabra (máximo 3 palabras) del nombre
/// (ej. `Pan` -> `PAN-001`, `Té` -> `TE-001`, `Gorra Plana Abierta` -> `GOR-PLA-ABI-001`).
abstract final class ProductSkuGenerator {
  static String normalize(String input) =>
      CategoryCodeGenerator.normalize(input);

  static String formatSequence(int sequenceNumber) =>
      CategoryCodeGenerator.formatSequence(sequenceNumber);

  static int nextGlobalSequence(Iterable<String> existingSkus) =>
      CategoryCodeGenerator.nextGlobalSequence(existingSkus);

  static String ensureTrailingSequence(String rawSku, int sequenceNumber) =>
      CategoryCodeGenerator.ensureTrailingSequence(rawSku, sequenceNumber);

  /// Extrae hasta [lettersPerWord] letras ASCII (sin acentos) por cada palabra
  /// alfabética del nombre, tomando como máximo [maxWords] palabras separadas por `-`.
  /// Si no hay palabras alfabéticas (ej. solo dígitos), intenta hasta 3 caracteres
  /// alfanuméricos o usa `PRD`.
  static String extractPrefix(
    String productName, {
    int maxWords = 3,
    int lettersPerWord = 3,
  }) {
    final segments = <String>[];
    final tokens = productName.trim().split(RegExp(r'[\s\-_/]+'));

    for (final token in tokens) {
      if (token.isEmpty) continue;
      // Omite medidas o códigos que inician con dígito (ej. `600ml`, `25x35`)
      // para evitar sufijos ruidosos como `ML` o `X`.
      if (RegExp(r'^\d').hasMatch(token)) continue;
      final lettersOnly = token.replaceAll(
        RegExp(r'[^A-Za-zÁÉÍÓÚÜÑáéíóúüñ]'),
        '',
      );
      if (lettersOnly.isEmpty) continue;
      final part = CategoryCodeGenerator.extractPrefix(
        lettersOnly,
        length: lettersPerWord,
      );
      if (part.isNotEmpty) {
        segments.add(part);
        if (segments.length == maxWords) break;
      }
    }

    if (segments.isNotEmpty) {
      return segments.join('-');
    }

    final alphaNum = CategoryCodeGenerator.extractPrefix(
      productName,
      length: lettersPerWord,
    );
    return alphaNum.isNotEmpty ? alphaNum : 'PRD';
  }

  /// Sugiere el SKU en vivo mientras el usuario escribe el nombre del producto:
  /// - Sin nombre: devuelve el número incremental (`001`).
  /// - Con nombre: antepone hasta 3 letras por palabra (máx. 3 palabras) + `-`
  ///   (`PAN-001`, `TE-001`, `GOR-PLA-ABI-001`).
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

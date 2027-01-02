import '../../../../core/database/app_database.dart';
import '../../../../core/database/converters/money_mapper.dart';
import '../../../../core/database/daos/variants_dao.dart';
import '../../domain/entities/product_variant.dart';
import '../../domain/entities/variant_attribute.dart';
import '../../domain/repositories/variants_repository.dart';

/// Mappers puros entre filas Drift y Entities del catálogo de variantes.
abstract final class VariantMappers {
  static VariantAttributeValue valueFromData(
    VariantAttributeValueData data, {
    String attributeName = '',
  }) {
    return VariantAttributeValue(
      id: data.id,
      attributeId: data.attributeId,
      name: data.name,
      attributeName: attributeName,
      isActive: data.isActive,
      isSystem: data.isSystem,
    );
  }

  static VariantAttribute attributeFromData(
    VariantAttributeData data, {
    List<VariantAttributeValueData> valueRows = const [],
  }) {
    return VariantAttribute(
      id: data.id,
      name: data.name,
      description: data.description,
      isActive: data.isActive,
      isSystem: data.isSystem,
      values: valueRows
          .map((v) => valueFromData(v, attributeName: data.name))
          .toList(growable: false),
    );
  }

  static ProductVariant productVariantFromData(
    ProductVariantData data, {
    List<VariantAttributeValue> attributeValues = const [],
  }) {
    return ProductVariant(
      id: data.id,
      productId: data.productId,
      sku: data.sku,
      label: data.label,
      salePrice: data.salePriceCents == null
          ? null
          : MoneyMapper.fromCents(data.salePriceCents!),
      isActive: data.isActive,
      attributeValues: attributeValues,
    );
  }

  static SaveProductVariantsDaoParams toSaveProductVariantsDaoParams(
    SaveProductVariantsParams params,
  ) {
    return SaveProductVariantsDaoParams(
      productId: params.productId,
      trackStockByVariant: params.trackStockByVariant,
      optionalAttributeIds: params.optionalAttributeIds,
      variants: params.variants
          .map(
            (item) => ProductVariantDaoItem(
              id: item.id,
              sku: item.sku,
              label: item.label,
              salePriceCents: item.salePrice == null
                  ? null
                  : MoneyMapper.toCents(item.salePrice!),
              isActive: item.isActive,
              attributeValueIds: item.attributeValueIds,
            ),
          )
          .toList(growable: false),
    );
  }

  /// Hidrata los IDs de atributos opcionales agrupados por `productId`.
  static Future<Map<String, List<String>>> loadOptionalAttributeIdsByProduct(
    VariantsDao dao,
  ) async {
    final rows = await dao.getAllProductOptionalAttributes();
    final result = <String, List<String>>{};
    for (final row in rows) {
      result.putIfAbsent(row.productId, () => []).add(row.attributeId);
    }
    return result;
  }

  /// Hidrata todas las variantes agrupadas por `productId` desde [VariantsDao].
  static Future<Map<String, List<ProductVariant>>> loadVariantsByProduct(
    VariantsDao dao,
  ) async {
    final (variants, links, values, attributes) = await (
      dao.getAllProductVariants(),
      dao.getAllProductVariantValues(),
      dao.getVariantAttributeValues(),
      dao.getVariantAttributes(),
    ).wait;

    final attrNameById = {for (final a in attributes) a.id: a.name};
    final valueById = {
      for (final v in values)
        v.id: valueFromData(
          v,
          attributeName: attrNameById[v.attributeId] ?? '',
        ),
    };
    final valuesByVariantId = <String, List<VariantAttributeValue>>{};
    for (final link in links) {
      final val = valueById[link.attributeValueId];
      if (val != null) {
        valuesByVariantId.putIfAbsent(link.productVariantId, () => []).add(val);
      }
    }

    final result = <String, List<ProductVariant>>{};
    for (final row in variants) {
      result
          .putIfAbsent(row.productId, () => [])
          .add(
            productVariantFromData(
              row,
              attributeValues: valuesByVariantId[row.id] ?? const [],
            ),
          );
    }
    return result;
  }

  /// Hidrata las variantes de un solo producto desde [VariantsDao].
  static Future<List<ProductVariant>> loadVariantsForProduct(
    VariantsDao dao,
    String productId,
  ) async {
    final rows = await dao.getVariantsForProduct(productId);
    if (rows.isEmpty) return const [];
    final (links, values, attributes) = await (
      dao.getValuesForVariants(rows.map((r) => r.id)),
      dao.getVariantAttributeValues(),
      dao.getVariantAttributes(),
    ).wait;

    final attrNameById = {for (final a in attributes) a.id: a.name};
    final valueById = {
      for (final v in values)
        v.id: valueFromData(
          v,
          attributeName: attrNameById[v.attributeId] ?? '',
        ),
    };
    final valuesByVariantId = <String, List<VariantAttributeValue>>{};
    for (final link in links) {
      final val = valueById[link.attributeValueId];
      if (val != null) {
        valuesByVariantId.putIfAbsent(link.productVariantId, () => []).add(val);
      }
    }

    return rows
        .map(
          (row) => productVariantFromData(
            row,
            attributeValues: valuesByVariantId[row.id] ?? const [],
          ),
        )
        .toList(growable: false);
  }
}

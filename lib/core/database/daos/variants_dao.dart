import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';

import '../app_database.dart';
import '../tables/product_optional_attributes_table.dart';
import '../tables/product_variant_values_table.dart';
import '../tables/product_variants_table.dart';
import '../tables/products_table.dart';
import '../tables/variant_attribute_values_table.dart';
import '../tables/variant_attributes_table.dart';

part 'variants_dao.g.dart';

final class CreateVariantAttributeDaoParams extends Equatable {
  const CreateVariantAttributeDaoParams({
    required this.name,
    this.description,
    this.isActive = true,
  });

  final String name;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props => [name, description, isActive];
}

final class UpdateVariantAttributeDaoParams extends Equatable {
  const UpdateVariantAttributeDaoParams({
    required this.id,
    required this.name,
    this.description,
    required this.isActive,
  });

  final int id;
  final String name;
  final String? description;
  final bool isActive;

  @override
  List<Object?> get props => [id, name, description, isActive];
}

final class CreateVariantAttributeValueDaoParams extends Equatable {
  const CreateVariantAttributeValueDaoParams({
    required this.attributeId,
    required this.name,
    this.isActive = true,
  });

  final int attributeId;
  final String name;
  final bool isActive;

  @override
  List<Object?> get props => [attributeId, name, isActive];
}

final class UpdateVariantAttributeValueDaoParams extends Equatable {
  const UpdateVariantAttributeValueDaoParams({
    required this.id,
    required this.name,
    required this.isActive,
  });

  final int id;
  final String name;
  final bool isActive;

  @override
  List<Object?> get props => [id, name, isActive];
}

final class ProductVariantDaoItem extends Equatable {
  const ProductVariantDaoItem({
    this.id,
    required this.sku,
    required this.label,
    this.salePriceCents,
    this.isActive = true,
    this.attributeValueIds = const [],
  });

  final int? id;
  final String sku;
  final String label;
  final int? salePriceCents;
  final bool isActive;
  final List<int> attributeValueIds;

  @override
  List<Object?> get props => [
    id,
    sku,
    label,
    salePriceCents,
    isActive,
    attributeValueIds,
  ];
}

final class SaveProductVariantsDaoParams extends Equatable {
  const SaveProductVariantsDaoParams({
    required this.productId,
    required this.trackStockByVariant,
    required this.variants,
    this.optionalAttributeIds = const [],
  });

  final int productId;
  final bool trackStockByVariant;
  final List<ProductVariantDaoItem> variants;
  final List<int> optionalAttributeIds;

  @override
  List<Object?> get props => [
    productId,
    trackStockByVariant,
    variants,
    optionalAttributeIds,
  ];
}

/// DAO dedicado al catálogo global de atributos/valores de variante y variantes por producto.
@DriftAccessor(
  tables: [
    VariantAttributes,
    VariantAttributeValues,
    ProductVariants,
    ProductVariantValues,
    ProductOptionalAttributes,
    Products,
  ],
)
class VariantsDao extends DatabaseAccessor<AppDatabase>
    with _$VariantsDaoMixin {
  VariantsDao(super.db);

  // --- Atributos globales de variante ---

  Future<List<VariantAttributeData>> getVariantAttributes({
    bool onlyActive = false,
  }) {
    final query = select(variantAttributes)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (onlyActive) {
      query.where((t) => t.isActive.equals(true));
    }
    return query.get();
  }

  Future<VariantAttributeData?> getVariantAttributeById(int id) {
    return (select(
      variantAttributes,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<VariantAttributeData> insertVariantAttribute(
    CreateVariantAttributeDaoParams params,
  ) {
    return into(variantAttributes).insertReturning(
      VariantAttributesCompanion.insert(
        name: params.name,
        description: Value(params.description),
        isActive: Value(params.isActive),
      ),
    );
  }

  Future<VariantAttributeData?> updateVariantAttribute(
    UpdateVariantAttributeDaoParams params,
  ) async {
    final updated =
        await (update(
          variantAttributes,
        )..where((t) => t.id.equals(params.id))).write(
          VariantAttributesCompanion(
            name: Value(params.name),
            description: Value(params.description),
            isActive: Value(params.isActive),
          ),
        );
    if (updated == 0) return null;
    return getVariantAttributeById(params.id);
  }

  // --- Valores de atributos ---

  Future<List<VariantAttributeValueData>> getVariantAttributeValues({
    int? attributeId,
    bool onlyActive = false,
  }) {
    final query = select(variantAttributeValues)
      ..orderBy([(t) => OrderingTerm.asc(t.name)]);
    if (attributeId != null) {
      query.where((t) => t.attributeId.equals(attributeId));
    }
    if (onlyActive) {
      query.where((t) => t.isActive.equals(true));
    }
    return query.get();
  }

  Future<VariantAttributeValueData?> getVariantAttributeValueById(int id) {
    return (select(
      variantAttributeValues,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<VariantAttributeValueData> insertVariantAttributeValue(
    CreateVariantAttributeValueDaoParams params,
  ) {
    return into(variantAttributeValues).insertReturning(
      VariantAttributeValuesCompanion.insert(
        attributeId: params.attributeId,
        name: params.name,
        isActive: Value(params.isActive),
      ),
    );
  }

  Future<VariantAttributeValueData?> updateVariantAttributeValue(
    UpdateVariantAttributeValueDaoParams params,
  ) async {
    final updated =
        await (update(
          variantAttributeValues,
        )..where((t) => t.id.equals(params.id))).write(
          VariantAttributeValuesCompanion(
            name: Value(params.name),
            isActive: Value(params.isActive),
          ),
        );
    if (updated == 0) return null;
    return getVariantAttributeValueById(params.id);
  }

  // --- Variantes por producto ---

  Future<List<ProductVariantData>> getAllProductVariants({
    bool onlyActive = false,
  }) {
    final query = select(productVariants)
      ..orderBy([(t) => OrderingTerm.asc(t.label)]);
    if (onlyActive) {
      query.where((t) => t.isActive.equals(true));
    }
    return query.get();
  }

  Future<List<ProductVariantData>> getVariantsForProduct(
    int productId, {
    bool onlyActive = false,
  }) {
    final query = select(productVariants)
      ..where((t) => t.productId.equals(productId))
      ..orderBy([(t) => OrderingTerm.asc(t.label)]);
    if (onlyActive) {
      query.where((t) => t.isActive.equals(true));
    }
    return query.get();
  }

  Future<ProductVariantData?> getProductVariantById(int id) {
    return (select(
      productVariants,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<List<ProductVariantValueData>> getAllProductVariantValues() {
    return select(productVariantValues).get();
  }

  Future<List<ProductOptionalAttributeData>> getAllProductOptionalAttributes() {
    return select(productOptionalAttributes).get();
  }

  Future<List<int>> getOptionalAttributeIdsForProduct(int productId) async {
    final rows = await (select(
      productOptionalAttributes,
    )..where((t) => t.productId.equals(productId))).get();
    return rows.map((r) => r.attributeId).toList(growable: false);
  }

  Future<List<ProductVariantValueData>> getValuesForVariants(
    Iterable<int> variantIds,
  ) {
    final ids = variantIds.toSet().toList(growable: false);
    if (ids.isEmpty) return Future.value(const []);
    return (select(
      productVariantValues,
    )..where((t) => t.productVariantId.isIn(ids))).get();
  }

  Future<List<String>> getAllVariantSkus() async {
    final query = selectOnly(productVariants)
      ..addColumns([productVariants.sku]);
    final rows = await query.get();
    return rows
        .map((row) => row.read(productVariants.sku))
        .whereType<String>()
        .toList(growable: false);
  }

  /// Activa o desactiva el control de existencias por variante de un producto
  /// sin alterar sus variantes ni atributos opcionales ya configurados.
  Future<void> setTrackStockByVariant({
    required int productId,
    required bool enabled,
  }) async {
    await (update(products)..where((t) => t.id.equals(productId))).write(
      ProductsCompanion(trackStockByVariant: Value(enabled)),
    );
  }

  /// Sincroniza las variantes de un producto y su bandera `trackStockByVariant`
  /// en una transacción atómica, preservando IDs existentes para no romper
  /// referencias históricas de movimientos o saldos.
  Future<List<ProductVariantData>> saveProductVariants(
    SaveProductVariantsDaoParams params,
  ) {
    return transaction(() async {
      await (update(
        products,
      )..where((t) => t.id.equals(params.productId))).write(
        ProductsCompanion(
          trackStockByVariant: Value(params.trackStockByVariant),
        ),
      );

      await (delete(
        productOptionalAttributes,
      )..where((t) => t.productId.equals(params.productId))).go();
      if (params.optionalAttributeIds.isNotEmpty) {
        await batch((b) {
          b.insertAll(
            productOptionalAttributes,
            params.optionalAttributeIds
                .toSet()
                .map(
                  (attributeId) => ProductOptionalAttributesCompanion.insert(
                    productId: params.productId,
                    attributeId: attributeId,
                  ),
                )
                .toList(growable: false),
          );
        });
      }

      final existing = await getVariantsForProduct(params.productId);
      final existingIds = existing.map((v) => v.id).toSet();
      final retainedIds = <int>{};

      for (final item in params.variants) {
        late final int variantId;
        if (item.id != null && existingIds.contains(item.id)) {
          variantId = item.id!;
          retainedIds.add(variantId);
          await (update(
            productVariants,
          )..where((t) => t.id.equals(variantId))).write(
            ProductVariantsCompanion(
              sku: Value(item.sku),
              label: Value(item.label),
              salePriceCents: Value(item.salePriceCents),
              isActive: Value(item.isActive),
            ),
          );
          await (delete(
            productVariantValues,
          )..where((t) => t.productVariantId.equals(variantId))).go();
        } else {
          final created = await into(productVariants).insertReturning(
            ProductVariantsCompanion.insert(
              productId: params.productId,
              sku: item.sku,
              label: item.label,
              salePriceCents: Value(item.salePriceCents),
              isActive: Value(item.isActive),
            ),
          );
          variantId = created.id;
          retainedIds.add(variantId);
        }

        if (item.attributeValueIds.isNotEmpty) {
          await batch((b) {
            b.insertAll(
              productVariantValues,
              item.attributeValueIds
                  .toSet()
                  .map(
                    (valueId) => ProductVariantValuesCompanion.insert(
                      productVariantId: variantId,
                      attributeValueId: valueId,
                    ),
                  )
                  .toList(growable: false),
            );
          });
        }
      }

      // Desactiva variantes que se removieron del editor en vez de borrarlas
      // si ya pudieron haber tenido movimientos; si nunca se usaron, las elimina.
      final removedIds = existingIds.difference(retainedIds);
      for (final removedId in removedIds) {
        final hasMovements = await customSelect(
          'SELECT 1 FROM movements WHERE variant_id = ? LIMIT 1;',
          variables: [Variable.withInt(removedId)],
        ).getSingleOrNull();
        final hasStock = await customSelect(
          'SELECT 1 FROM point_stocks WHERE variant_id = ? AND (warehouse_stock_thousandths != 0 OR sales_stock_thousandths != 0) LIMIT 1;',
          variables: [Variable.withInt(removedId)],
        ).getSingleOrNull();

        if (hasMovements != null || hasStock != null) {
          await (update(productVariants)..where((t) => t.id.equals(removedId)))
              .write(const ProductVariantsCompanion(isActive: Value(false)));
        } else {
          await (delete(
            productVariants,
          )..where((t) => t.id.equals(removedId))).go();
        }
      }

      return getVariantsForProduct(params.productId);
    });
  }
}

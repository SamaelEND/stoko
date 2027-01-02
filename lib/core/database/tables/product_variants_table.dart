import 'package:drift/drift.dart';

import 'products_table.dart';

/// Variante concreta asignada a un producto (ej. Gorra Plana -> Abierta · Negro · M).
@DataClassName('ProductVariantData')
@TableIndex(name: 'idx_product_variants_product', columns: {#productId})
class ProductVariants extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId =>
      integer().references(Products, #id, onDelete: KeyAction.cascade)();
  TextColumn get sku => text().unique()();
  TextColumn get label => text()();
  IntColumn get salePriceCents => integer().nullable()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

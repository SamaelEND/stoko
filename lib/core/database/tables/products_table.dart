import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';
import 'categories_table.dart';

/// Tabla de productos reutilizables en unidad base con empaque opcional.
@DataClassName('ProductData')
@TableIndex(name: 'idx_products_category', columns: {#categoryId})
@TableIndex(name: 'idx_products_active_name', columns: {#isActive, #name})
@TableIndex(name: 'idx_products_category', columns: {#categoryId})
@TableIndex(name: 'idx_products_active_name', columns: {#isActive, #name})
class Products extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get categoryId => text().references(Categories, #id)();
  TextColumn get sku => text().unique()();
  TextColumn get name => text()();
  TextColumn get baseUnit => text()();
  BoolColumn get allowDecimals =>
      boolean().withDefault(const Constant(false))();
  IntColumn get salePriceCents => integer().nullable()();
  BoolColumn get trackStockByVariant =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

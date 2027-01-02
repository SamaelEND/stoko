import 'package:drift/drift.dart';

import 'categories_table.dart';

/// Tabla de productos reutilizables en unidad base con empaque opcional.
@DataClassName('ProductData')
class Products extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer().references(Categories, #id)();
  TextColumn get sku => text().unique()();
  TextColumn get name => text()();
  TextColumn get baseUnit => text()();
  BoolColumn get allowDecimals =>
      boolean().withDefault(const Constant(false))();
  IntColumn get salePriceCents => integer().nullable()();
  BoolColumn get trackStockByVariant =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();
}

import 'package:drift/drift.dart';

import 'categories_table.dart';
import 'product_variants_table.dart';
import 'products_table.dart';
import 'service_points_table.dart';

/// Tabla de historial inmutable de cortes (por producto o categoría) con cantidades en milésimas.
@DataClassName('ReconciliationSnapshotData')
@TableIndex(
  name: 'idx_reconciliation_snapshots_point_created',
  columns: {#servicePointId, #createdAt},
)
class ReconciliationSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get servicePointId => integer().references(ServicePoints, #id)();
  IntColumn get categoryId =>
      integer().nullable().references(Categories, #id)();
  IntColumn get productId => integer().nullable().references(Products, #id)();
  IntColumn get variantId => integer().nullable().references(
    ProductVariants,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get countTarget => text().withDefault(const Constant('TOTAL'))();
  TextColumn get scopeLabel => text()();
  TextColumn get baseUnit => text()();
  BoolColumn get allowDecimals =>
      boolean().withDefault(const Constant(false))();
  IntColumn get entriesThousandths => integer()();
  IntColumn get salesThousandths => integer()();
  IntColumn get otherOutThousandths => integer()();
  IntColumn get expectedWarehouseThousandths => integer()();
  IntColumn get expectedSalesThousandths => integer()();
  IntColumn get manualCountThousandths => integer()();
  IntColumn get differenceThousandths => integer()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

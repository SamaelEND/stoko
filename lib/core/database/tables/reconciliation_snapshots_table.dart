import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';
import 'categories_table.dart';
import 'product_variants_table.dart';
import 'products_table.dart';
import 'service_points_table.dart';

/// Instantáneas guardadas del Cuadrante de Cuadre (por categoría o producto).
@DataClassName('ReconciliationSnapshotData')
@TableIndex(
  name: 'idx_reconciliation_snapshots_point_created',
  columns: {#servicePointId, #createdAt},
)
@TableIndex(
  name: 'idx_reconciliation_snapshots_point_product',
  columns: {#servicePointId, #productId},
)
class ReconciliationSnapshots extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get servicePointId => text().references(ServicePoints, #id)();
  TextColumn get categoryId => text().nullable().references(Categories, #id)();
  TextColumn get productId => text().nullable().references(Products, #id)();
  TextColumn get variantId => text().nullable().references(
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

  @override
  Set<Column<Object>> get primaryKey => {id};
}

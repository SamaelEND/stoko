import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';
import 'people_table.dart';
import 'product_variants_table.dart';
import 'products_table.dart';
import 'service_points_table.dart';
import 'work_sessions_table.dart';
import 'work_shifts_table.dart';

/// Bitácora inmutable de movimientos de inventario con cantidades en milésimas.
@DataClassName('MovementData')
@TableIndex(
  name: 'idx_movements_point_created',
  columns: {#servicePointId, #createdAt},
)
@TableIndex(
  name: 'idx_movements_point_session',
  columns: {#servicePointId, #sessionId},
)
@TableIndex(
  name: 'idx_movements_point_product',
  columns: {#servicePointId, #productId},
)
@TableIndex(
  name: 'idx_movements_point_person',
  columns: {#servicePointId, #personId},
)
@TableIndex(
  name: 'idx_movements_session_shift',
  columns: {#sessionId, #shiftId},
)
@TableIndex(name: 'idx_movements_variant', columns: {#variantId})
class Movements extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get servicePointId => text().references(ServicePoints, #id)();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get variantId => text().nullable().references(
    ProductVariants,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get variantLabel => text().nullable()();
  TextColumn get personId => text().nullable().references(People, #id)();
  TextColumn get sessionId => text().nullable().references(
    WorkSessions,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get shiftId => text().nullable().references(
    WorkShifts,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get type => text()();
  TextColumn get zone => text()();
  IntColumn get quantityThousandths => integer()();
  BoolColumn get isPositive => boolean().withDefault(const Constant(true))();
  IntColumn get totalCostCents => integer().nullable()();
  TextColumn get note => text().nullable()();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

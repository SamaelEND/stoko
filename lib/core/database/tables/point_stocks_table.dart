import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';
import 'product_variants_table.dart';
import 'products_table.dart';
import 'service_points_table.dart';

/// Saldo actual por producto (y variante opcional) dividido en bodega y venta dentro de un punto.
@DataClassName('PointStockData')
@TableIndex(
  name: 'idx_point_stocks_point_product',
  columns: {#servicePointId, #productId},
)
class PointStocks extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get servicePointId => text().references(ServicePoints, #id)();
  TextColumn get productId => text().references(Products, #id)();
  TextColumn get variantId => text().nullable().references(
    ProductVariants,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get warehouseStockThousandths =>
      integer().withDefault(const Constant(0))();
  IntColumn get salesStockThousandths =>
      integer().withDefault(const Constant(0))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

import 'package:drift/drift.dart';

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
  IntColumn get id => integer().autoIncrement()();
  IntColumn get servicePointId => integer().references(ServicePoints, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get variantId => integer().nullable().references(
    ProductVariants,
    #id,
    onDelete: KeyAction.cascade,
  )();
  IntColumn get warehouseStockThousandths =>
      integer().withDefault(const Constant(0))();
  IntColumn get salesStockThousandths =>
      integer().withDefault(const Constant(0))();
}

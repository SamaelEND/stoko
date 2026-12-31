import 'package:drift/drift.dart';

import 'products_table.dart';
import 'service_points_table.dart';

/// Saldo actual por producto dividido en bodega y venta dentro de un punto.
@DataClassName('PointStockData')
class PointStocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get servicePointId => integer().references(ServicePoints, #id)();
  IntColumn get productId => integer().references(Products, #id)();
  IntColumn get warehouseStockThousandths =>
      integer().withDefault(const Constant(0))();
  IntColumn get salesStockThousandths =>
      integer().withDefault(const Constant(0))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {servicePointId, productId},
  ];
}

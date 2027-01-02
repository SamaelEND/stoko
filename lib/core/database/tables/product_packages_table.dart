import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';
import 'packages_table.dart';
import 'products_table.dart';

/// Asignación de una presentación del catálogo a un producto con su equivalencia propia.
@DataClassName('ProductPackageData')
@TableIndex(name: 'idx_product_packages_product', columns: {#productId})
@TableIndex(name: 'idx_product_packages_package', columns: {#packageId})
class ProductPackages extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get productId =>
      text().references(Products, #id, onDelete: KeyAction.cascade)();
  TextColumn get packageId =>
      text().references(Packages, #id, onDelete: KeyAction.restrict)();
  IntColumn get quantityPerPackageThousandths => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {productId, packageId, quantityPerPackageThousandths},
  ];
}

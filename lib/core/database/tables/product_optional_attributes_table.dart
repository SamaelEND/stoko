import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';
import 'products_table.dart';
import 'variant_attributes_table.dart';

/// Atributos opcionales habilitados para un producto al agregarlo al carrito.
@DataClassName('ProductOptionalAttributeData')
@TableIndex(name: 'idx_product_opt_attrs_product', columns: {#productId})
class ProductOptionalAttributes extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get productId =>
      text().references(Products, #id, onDelete: KeyAction.cascade)();
  TextColumn get attributeId =>
      text().references(VariantAttributes, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {productId, attributeId},
  ];
}

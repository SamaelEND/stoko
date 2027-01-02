import 'package:drift/drift.dart';

import 'products_table.dart';
import 'variant_attributes_table.dart';

/// Atributos opcionales habilitados para un producto al agregarlo al carrito
/// (ej. una gorra permite elegir Color, Logo y Talla, pero no Sabor).
@DataClassName('ProductOptionalAttributeData')
class ProductOptionalAttributes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productId =>
      integer().references(Products, #id, onDelete: KeyAction.cascade)();
  IntColumn get attributeId => integer().references(
    VariantAttributes,
    #id,
    onDelete: KeyAction.cascade,
  )();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {productId, attributeId},
  ];
}

import 'package:drift/drift.dart';

import 'product_variants_table.dart';
import 'variant_attribute_values_table.dart';

/// Relación entre una variante de producto y los valores de atributo que la componen.
@DataClassName('ProductVariantValueData')
class ProductVariantValues extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get productVariantId =>
      integer().references(ProductVariants, #id, onDelete: KeyAction.cascade)();
  IntColumn get attributeValueId => integer().references(
    VariantAttributeValues,
    #id,
    onDelete: KeyAction.restrict,
  )();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {productVariantId, attributeValueId},
  ];
}

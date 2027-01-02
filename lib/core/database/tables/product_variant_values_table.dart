import 'package:drift/drift.dart';

import '../../utils/uuid_v7.dart';
import 'product_variants_table.dart';
import 'variant_attribute_values_table.dart';

/// Relación entre una variante de producto y los valores de atributo que la componen.
@DataClassName('ProductVariantValueData')
@TableIndex(
  name: 'idx_product_variant_values_value',
  columns: {#attributeValueId},
)
class ProductVariantValues extends Table {
  TextColumn get id => text().clientDefault(UuidV7.generate)();
  TextColumn get productVariantId =>
      text().references(ProductVariants, #id, onDelete: KeyAction.cascade)();
  TextColumn get attributeValueId => text().references(
    VariantAttributeValues,
    #id,
    onDelete: KeyAction.restrict,
  )();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {productVariantId, attributeValueId},
  ];
}

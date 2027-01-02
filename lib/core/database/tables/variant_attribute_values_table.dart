import 'package:drift/drift.dart';

import 'variant_attributes_table.dart';

/// Valores reutilizables asociados a un atributo de variante (ej. Rojo, M, Abierta).
@DataClassName('VariantAttributeValueData')
class VariantAttributeValues extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get attributeId => integer().references(
    VariantAttributes,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get name => text()();
  BoolColumn get isActive => boolean().withDefault(const Constant(true))();

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {attributeId, name},
  ];
}

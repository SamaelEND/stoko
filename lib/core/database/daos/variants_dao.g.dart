// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'variants_dao.dart';

// ignore_for_file: type=lint
mixin _$VariantsDaoMixin on DatabaseAccessor<AppDatabase> {
  $VariantAttributesTable get variantAttributes =>
      attachedDatabase.variantAttributes;
  $VariantAttributeValuesTable get variantAttributeValues =>
      attachedDatabase.variantAttributeValues;
  $CategoriesTable get categories => attachedDatabase.categories;
  $ProductsTable get products => attachedDatabase.products;
  $ProductVariantsTable get productVariants => attachedDatabase.productVariants;
  $ProductVariantValuesTable get productVariantValues =>
      attachedDatabase.productVariantValues;
  $ProductOptionalAttributesTable get productOptionalAttributes =>
      attachedDatabase.productOptionalAttributes;
  VariantsDaoManager get managers => VariantsDaoManager(this);
}

class VariantsDaoManager {
  final _$VariantsDaoMixin _db;
  VariantsDaoManager(this._db);
  $$VariantAttributesTableTableManager get variantAttributes =>
      $$VariantAttributesTableTableManager(
        _db.attachedDatabase,
        _db.variantAttributes,
      );
  $$VariantAttributeValuesTableTableManager get variantAttributeValues =>
      $$VariantAttributeValuesTableTableManager(
        _db.attachedDatabase,
        _db.variantAttributeValues,
      );
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db.attachedDatabase, _db.products);
  $$ProductVariantsTableTableManager get productVariants =>
      $$ProductVariantsTableTableManager(
        _db.attachedDatabase,
        _db.productVariants,
      );
  $$ProductVariantValuesTableTableManager get productVariantValues =>
      $$ProductVariantValuesTableTableManager(
        _db.attachedDatabase,
        _db.productVariantValues,
      );
  $$ProductOptionalAttributesTableTableManager get productOptionalAttributes =>
      $$ProductOptionalAttributesTableTableManager(
        _db.attachedDatabase,
        _db.productOptionalAttributes,
      );
}

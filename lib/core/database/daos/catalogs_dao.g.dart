// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalogs_dao.dart';

// ignore_for_file: type=lint
mixin _$CatalogsDaoMixin on DatabaseAccessor<AppDatabase> {
  $CategoriesTable get categories => attachedDatabase.categories;
  $ProductsTable get products => attachedDatabase.products;
  $PackagesTable get packages => attachedDatabase.packages;
  $ProductPackagesTable get productPackages => attachedDatabase.productPackages;
  $PeopleTable get people => attachedDatabase.people;
  CatalogsDaoManager get managers => CatalogsDaoManager(this);
}

class CatalogsDaoManager {
  final _$CatalogsDaoMixin _db;
  CatalogsDaoManager(this._db);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db.attachedDatabase, _db.products);
  $$PackagesTableTableManager get packages =>
      $$PackagesTableTableManager(_db.attachedDatabase, _db.packages);
  $$ProductPackagesTableTableManager get productPackages =>
      $$ProductPackagesTableTableManager(
        _db.attachedDatabase,
        _db.productPackages,
      );
  $$PeopleTableTableManager get people =>
      $$PeopleTableTableManager(_db.attachedDatabase, _db.people);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service_points_dao.dart';

// ignore_for_file: type=lint
mixin _$ServicePointsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ServicePointsTable get servicePoints => attachedDatabase.servicePoints;
  $CategoriesTable get categories => attachedDatabase.categories;
  $ProductsTable get products => attachedDatabase.products;
  $ProductVariantsTable get productVariants => attachedDatabase.productVariants;
  $PointStocksTable get pointStocks => attachedDatabase.pointStocks;
  $PeopleTable get people => attachedDatabase.people;
  $WorkSessionsTable get workSessions => attachedDatabase.workSessions;
  $WorkShiftsTable get workShifts => attachedDatabase.workShifts;
  $MovementsTable get movements => attachedDatabase.movements;
  ServicePointsDaoManager get managers => ServicePointsDaoManager(this);
}

class ServicePointsDaoManager {
  final _$ServicePointsDaoMixin _db;
  ServicePointsDaoManager(this._db);
  $$ServicePointsTableTableManager get servicePoints =>
      $$ServicePointsTableTableManager(_db.attachedDatabase, _db.servicePoints);
  $$CategoriesTableTableManager get categories =>
      $$CategoriesTableTableManager(_db.attachedDatabase, _db.categories);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db.attachedDatabase, _db.products);
  $$ProductVariantsTableTableManager get productVariants =>
      $$ProductVariantsTableTableManager(
        _db.attachedDatabase,
        _db.productVariants,
      );
  $$PointStocksTableTableManager get pointStocks =>
      $$PointStocksTableTableManager(_db.attachedDatabase, _db.pointStocks);
  $$PeopleTableTableManager get people =>
      $$PeopleTableTableManager(_db.attachedDatabase, _db.people);
  $$WorkSessionsTableTableManager get workSessions =>
      $$WorkSessionsTableTableManager(_db.attachedDatabase, _db.workSessions);
  $$WorkShiftsTableTableManager get workShifts =>
      $$WorkShiftsTableTableManager(_db.attachedDatabase, _db.workShifts);
  $$MovementsTableTableManager get movements =>
      $$MovementsTableTableManager(_db.attachedDatabase, _db.movements);
}

// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movements_dao.dart';

// ignore_for_file: type=lint
mixin _$MovementsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ServicePointsTable get servicePoints => attachedDatabase.servicePoints;
  $CategoriesTable get categories => attachedDatabase.categories;
  $ProductsTable get products => attachedDatabase.products;
  $ProductVariantsTable get productVariants => attachedDatabase.productVariants;
  $PeopleTable get people => attachedDatabase.people;
  $WorkSessionsTable get workSessions => attachedDatabase.workSessions;
  $WorkShiftsTable get workShifts => attachedDatabase.workShifts;
  $MovementsTable get movements => attachedDatabase.movements;
  $PointStocksTable get pointStocks => attachedDatabase.pointStocks;
  MovementsDaoManager get managers => MovementsDaoManager(this);
}

class MovementsDaoManager {
  final _$MovementsDaoMixin _db;
  MovementsDaoManager(this._db);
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
  $$PeopleTableTableManager get people =>
      $$PeopleTableTableManager(_db.attachedDatabase, _db.people);
  $$WorkSessionsTableTableManager get workSessions =>
      $$WorkSessionsTableTableManager(_db.attachedDatabase, _db.workSessions);
  $$WorkShiftsTableTableManager get workShifts =>
      $$WorkShiftsTableTableManager(_db.attachedDatabase, _db.workShifts);
  $$MovementsTableTableManager get movements =>
      $$MovementsTableTableManager(_db.attachedDatabase, _db.movements);
  $$PointStocksTableTableManager get pointStocks =>
      $$PointStocksTableTableManager(_db.attachedDatabase, _db.pointStocks);
}

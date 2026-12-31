// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'work_sessions_dao.dart';

// ignore_for_file: type=lint
mixin _$WorkSessionsDaoMixin on DatabaseAccessor<AppDatabase> {
  $ServicePointsTable get servicePoints => attachedDatabase.servicePoints;
  $WorkSessionsTable get workSessions => attachedDatabase.workSessions;
  $PeopleTable get people => attachedDatabase.people;
  $WorkShiftsTable get workShifts => attachedDatabase.workShifts;
  WorkSessionsDaoManager get managers => WorkSessionsDaoManager(this);
}

class WorkSessionsDaoManager {
  final _$WorkSessionsDaoMixin _db;
  WorkSessionsDaoManager(this._db);
  $$ServicePointsTableTableManager get servicePoints =>
      $$ServicePointsTableTableManager(_db.attachedDatabase, _db.servicePoints);
  $$WorkSessionsTableTableManager get workSessions =>
      $$WorkSessionsTableTableManager(_db.attachedDatabase, _db.workSessions);
  $$PeopleTableTableManager get people =>
      $$PeopleTableTableManager(_db.attachedDatabase, _db.people);
  $$WorkShiftsTableTableManager get workShifts =>
      $$WorkShiftsTableTableManager(_db.attachedDatabase, _db.workShifts);
}

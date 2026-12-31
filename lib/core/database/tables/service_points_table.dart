import 'package:drift/drift.dart';

/// Tabla de puntos de servicio (lugares, eventos o jornadas).
@DataClassName('ServicePointData')
class ServicePoints extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  DateTimeColumn get startDate => dateTime()();
  DateTimeColumn get endDate => dateTime().nullable()();
  TextColumn get status => text()();
  TextColumn get timezone =>
      text().withDefault(const Constant('America/Merida'))();
  IntColumn get originPointId =>
      integer().nullable().references(ServicePoints, #id)();
}

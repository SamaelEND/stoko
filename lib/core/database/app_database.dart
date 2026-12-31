import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/catalogs_dao.dart';
import 'daos/movements_dao.dart';
import 'daos/reports_dao.dart';
import 'daos/service_points_dao.dart';
import 'daos/work_sessions_dao.dart';
import 'tables/categories_table.dart';
import 'tables/movements_table.dart';
import 'tables/people_table.dart';
import 'tables/point_stocks_table.dart';
import 'tables/product_packages_table.dart';
import 'tables/products_table.dart';
import 'tables/reconciliation_snapshots_table.dart';
import 'tables/service_points_table.dart';
import 'tables/work_sessions_table.dart';

part 'app_database.g.dart';

/// Base de datos SQLite local de Stoko gestionada con Drift.
@DriftDatabase(
  tables: [
    Categories,
    Products,
    ProductPackages,
    People,
    ServicePoints,
    PointStocks,
    Movements,
    ReconciliationSnapshots,
    WorkSessions,
  ],
  daos: [
    CatalogsDao,
    ServicePointsDao,
    MovementsDao,
    ReportsDao,
    WorkSessionsDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  static const String databaseFileName = 'stoko.db';

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) => migrator.createAll(),
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(products, products.salePriceCents);
      }
    },
    beforeOpen: (details) async {
      // SQLite desactiva las claves foráneas por defecto en cada conexión.
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  /// Fuerza el volcado del WAL antes de exportar o respaldar el archivo .db.
  Future<void> checkpointWal() async {
    await customStatement('PRAGMA wal_checkpoint(TRUNCATE);');
  }

  /// Devuelve la ruta estándar del archivo `stoko.db` en el almacenamiento local.
  static Future<File> resolveDatabaseFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File(p.join(directory.path, databaseFileName));
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final file = await AppDatabase.resolveDatabaseFile();
    return NativeDatabase.createInBackground(file);
  });
}

import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'daos/catalogs_dao.dart';
import 'daos/expenses_dao.dart';
import 'daos/movements_dao.dart';
import 'daos/reports_dao.dart';
import 'daos/service_points_dao.dart';
import 'daos/work_sessions_dao.dart';
import 'tables/categories_table.dart';
import 'tables/expense_categories_table.dart';
import 'tables/expenses_table.dart';
import 'tables/movements_table.dart';
import 'tables/packages_table.dart';
import 'tables/people_table.dart';
import 'tables/point_stocks_table.dart';
import 'tables/product_packages_table.dart';
import 'tables/products_table.dart';
import 'tables/reconciliation_snapshots_table.dart';
import 'tables/service_points_table.dart';
import 'tables/work_sessions_table.dart';
import 'tables/work_shifts_table.dart';

part 'app_database.g.dart';

/// Base de datos SQLite local de Stoko gestionada con Drift.
@DriftDatabase(
  tables: [
    Categories,
    Products,
    Packages,
    ProductPackages,
    People,
    ServicePoints,
    PointStocks,
    Movements,
    ReconciliationSnapshots,
    WorkSessions,
    WorkShifts,
    ExpenseCategories,
    Expenses,
  ],
  daos: [CatalogsDao, ServicePointsDao, MovementsDao, ReportsDao, WorkSessionsDao, ExpensesDao],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  static const String databaseFileName = 'stoko.db';

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _seedDefaultCategories();
      await _seedDefaultExpenseCategories();
      await _seedDefaultPackages();
    },
    onUpgrade: (migrator, from, to) async {
      // v1 -> v2: tablas de gastos operativos, descripción de categorías y presentaciones.
      if (from < 2) {
        await migrator.addColumn(categories, categories.description);
        await migrator.createTable(expenseCategories);
        await migrator.createTable(expenses);
        await migrator.createTable(packages);
        for (final entity in allSchemaEntities) {
          if (entity is Index && entity.entityName.startsWith('idx_expenses')) {
            await migrator.createIndex(entity);
          }
        }
        await _seedDefaultCategories();
        await _seedDefaultExpenseCategories();
        await _seedDefaultPackages();
      }
    },
    beforeOpen: (details) async {
      // SQLite desactiva las claves foráneas por defecto en cada conexión.
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  /// Siembra categorías base de productos para capturar el catálogo sin empezar de cero.
  /// Idempotente: no inserta si ya existe alguna categoría.
  Future<void> _seedDefaultCategories() async {
    final existing = await customSelect('SELECT COUNT(*) AS total FROM categories;').getSingle();
    if (((existing.data['total'] as int?) ?? 0) > 0) return;

    await batch((batch) {
      batch.insertAll(categories, [
        CategoriesCompanion.insert(
          code: 'ABA-001',
          name: 'Abarrotes',
          description: const Value('Productos de despensa y consumo básico.'),
        ),
        CategoriesCompanion.insert(
          code: 'BEB-001',
          name: 'Bebidas',
          description: const Value('Refrescos, jugos, agua y bebidas en general.'),
        ),
        CategoriesCompanion.insert(
          code: 'BOT-001',
          name: 'Botanas',
          description: const Value('Frituras, dulces y snacks.'),
        ),
        CategoriesCompanion.insert(
          code: 'LIM-001',
          name: 'Limpieza',
          description: const Value('Artículos de limpieza para el hogar o negocio.'),
        ),
        CategoriesCompanion.insert(
          code: 'ACC-001',
          name: 'Accesorios',
          description: const Value('Accesorios para el hogar o negocio.'),
        ),

        CategoriesCompanion.insert(
          code: 'ROP-001',
          name: 'Ropa',
          description: const Value('Prendas de vestir y accesorios textiles.'),
        ),
      ], mode: InsertMode.insertOrIgnore);
    });
  }

  /// Siembra las categorías de gasto iniciales para operación inmediata.
  /// Idempotente: no inserta si ya existe alguna categoría de gasto.
  Future<void> _seedDefaultExpenseCategories() async {
    final existing = await customSelect('SELECT COUNT(*) AS total FROM expense_categories;').getSingle();
    if (((existing.data['total'] as int?) ?? 0) > 0) return;

    final createdAt = DateTime.now().toUtc();
    await batch((batch) {
      batch.insertAll(expenseCategories, [
        ExpenseCategoriesCompanion.insert(
          code: 'INS-001',
          name: 'Insumos',
          description: const Value('Materiales, empaques y artículos de consumo operativo.'),
          createdAt: createdAt,
        ),
        ExpenseCategoriesCompanion.insert(
          code: 'TRA-001',
          name: 'Transporte',
          description: const Value('Combustible, fletes, estacionamiento y viáticos de traslado.'),
          createdAt: createdAt,
        ),
        ExpenseCategoriesCompanion.insert(
          code: 'SER-001',
          name: 'Servicios',
          description: const Value('Renta, luz, agua, internet y servicios contratados.'),
          createdAt: createdAt,
        ),
        ExpenseCategoriesCompanion.insert(
          code: 'NOM-001',
          name: 'Nómina',
          description: const Value('Sueldos, pagos al personal y prestaciones.'),
          createdAt: createdAt,
        ),
        ExpenseCategoriesCompanion.insert(
          code: 'OTR-001',
          name: 'Otros',
          description: const Value('Gastos no incluidos en las demás categorías.'),
          createdAt: createdAt,
        ),
      ], mode: InsertMode.insertOrIgnore);
    });
  }

  /// Siembra las presentaciones base para capturar productos sin escribirlas manualmente.
  /// Idempotente: no inserta si ya existe alguna presentación.
  Future<void> _seedDefaultPackages() async {
    final existing = await customSelect('SELECT COUNT(*) AS total FROM packages;').getSingle();
    if (((existing.data['total'] as int?) ?? 0) > 0) return;

    await batch((batch) {
      batch.insertAll(packages, [
        PackagesCompanion.insert(
          name: 'Caja',
          description: const Value('Contenedor con varias unidades del producto.'),
        ),
        PackagesCompanion.insert(
          name: 'Paquete',
          description: const Value('Conjunto pequeño de unidades empaquetadas.'),
        ),
        PackagesCompanion.insert(name: 'Bolsa', description: const Value('Contenedor flexible para agrupar unidades.')),
        PackagesCompanion.insert(name: 'Reja', description: const Value('Charola o reja con unidades agrupadas.')),
        PackagesCompanion.insert(name: 'Docena', description: const Value('Grupo de doce unidades.')),
      ], mode: InsertMode.insertOrIgnore);
    });
  }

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

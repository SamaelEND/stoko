import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../utils/uuid_v7.dart';
import 'daos/catalogs_dao.dart';
import 'daos/expenses_dao.dart';
import 'daos/movements_dao.dart';
import 'daos/reports_dao.dart';
import 'daos/service_points_dao.dart';
import 'daos/variants_dao.dart';
import 'daos/work_sessions_dao.dart';
import 'tables/categories_table.dart';
import 'tables/expense_categories_table.dart';
import 'tables/expenses_table.dart';
import 'tables/movements_table.dart';
import 'tables/packages_table.dart';
import 'tables/people_table.dart';
import 'tables/point_stocks_table.dart';
import 'tables/product_optional_attributes_table.dart';
import 'tables/product_packages_table.dart';
import 'tables/product_variant_values_table.dart';
import 'tables/product_variants_table.dart';
import 'tables/products_table.dart';
import 'tables/reconciliation_snapshots_table.dart';
import 'tables/service_points_table.dart';
import 'tables/variant_attribute_values_table.dart';
import 'tables/variant_attributes_table.dart';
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
    VariantAttributes,
    VariantAttributeValues,
    ProductVariants,
    ProductVariantValues,
    ProductOptionalAttributes,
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
  daos: [
    CatalogsDao,
    VariantsDao,
    ServicePointsDao,
    MovementsDao,
    ReportsDao,
    WorkSessionsDao,
    ExpensesDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  AppDatabase.forTesting(super.e);

  static const String databaseFileName = 'stoko.db';

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (migrator) async {
      await migrator.createAll();
      await _createPointStockPartialIndexes();
      await _seedDefaultCategories();
      await _seedDefaultExpenseCategories();
      await _seedDefaultPackages();
      await _seedDefaultVariantAttributes();
    },
    beforeOpen: (details) async {
      // SQLite desactiva las claves foráneas por defecto en cada conexión.
      await customStatement('PRAGMA foreign_keys = ON;');
    },
  );

  /// Garantiza unicidad de saldos tanto para productos sin variante (`variant_id IS NULL`)
  /// como para combinaciones con variante (`variant_id IS NOT NULL`) en SQLite.
  Future<void> _createPointStockPartialIndexes() async {
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_point_stocks_point_product_no_variant '
      'ON point_stocks (service_point_id, product_id) WHERE variant_id IS NULL;',
    );
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_point_stocks_point_product_variant '
      'ON point_stocks (service_point_id, product_id, variant_id) WHERE variant_id IS NOT NULL;',
    );
  }

  /// Siembra una categoría base universal del sistema para operar de inmediato.
  /// Idempotente: no inserta si ya existe alguna categoría.
  Future<void> _seedDefaultCategories() async {
    final existing = await customSelect(
      'SELECT COUNT(*) AS total FROM categories;',
    ).getSingle();
    if (((existing.data['total'] as int?) ?? 0) > 0) return;

    await into(categories).insert(
      CategoriesCompanion.insert(
        code: 'GEN-001',
        name: 'General',
        description: const Value('Categoría general para cualquier producto.'),
        isSystem: const Value(true),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  /// Siembra una categoría de gasto base universal del sistema.
  /// Idempotente: no inserta si ya existe alguna categoría de gasto.
  Future<void> _seedDefaultExpenseCategories() async {
    final existing = await customSelect(
      'SELECT COUNT(*) AS total FROM expense_categories;',
    ).getSingle();
    if (((existing.data['total'] as int?) ?? 0) > 0) return;

    await into(expenseCategories).insert(
      ExpenseCategoriesCompanion.insert(
        code: 'SER-001',
        name: 'Servicios',
        description: const Value(
          'Renta, luz, agua, internet y servicios contratados.',
        ),
        isSystem: const Value(true),
        createdAt: DateTime.now().toUtc(),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  /// Siembra una presentación base universal del sistema.
  /// Idempotente: no inserta si ya existe alguna presentación.
  Future<void> _seedDefaultPackages() async {
    final existing = await customSelect(
      'SELECT COUNT(*) AS total FROM packages;',
    ).getSingle();
    if (((existing.data['total'] as int?) ?? 0) > 0) return;

    await into(packages).insert(
      PackagesCompanion.insert(
        name: 'Caja',
        description: const Value(
          'Contenedor con varias unidades del producto.',
        ),
        isSystem: const Value(true),
      ),
      mode: InsertMode.insertOrIgnore,
    );
  }

  /// Siembra un atributo y valor base universal del sistema para variantes.
  /// Idempotente: no inserta si ya existe algún atributo.
  Future<void> _seedDefaultVariantAttributes() async {
    final existing = await customSelect(
      'SELECT COUNT(*) AS total FROM variant_attributes;',
    ).getSingle();
    if (((existing.data['total'] as int?) ?? 0) > 0) return;

    final attr = await into(variantAttributes).insertReturning(
      VariantAttributesCompanion.insert(
        name: 'Tipo',
        description: const Value(
          'Modelo, estilo o acabado del producto (ej. Estándar).',
        ),
        isSystem: const Value(true),
      ),
      mode: InsertMode.insertOrIgnore,
    );
    await into(variantAttributeValues).insert(
      VariantAttributeValuesCompanion.insert(
        attributeId: attr.id,
        name: 'Estándar',
        isSystem: const Value(true),
      ),
      mode: InsertMode.insertOrIgnore,
    );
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

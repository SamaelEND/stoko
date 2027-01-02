import 'dart:io';

import 'package:drift/drift.dart'
    show GeneratedDatabase, MigrationStrategy, Table, TableInfo;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';

/// Base mínima de sondeo para preparar un archivo con esquema v1 antes de abrir [AppDatabase].
final class _V1ProbeDatabase extends GeneratedDatabase {
  _V1ProbeDatabase(super.executor);

  @override
  Iterable<TableInfo<Table, Object?>> get allTables => const [];

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration =>
      MigrationStrategy(onCreate: (_) async {}, onUpgrade: (_, _, _) async {});
}

void main() {
  test('crea el esquema v2 completo con todas las tablas, columnas, índices, foreign keys y semillas', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    expect(db.schemaVersion, 2);

    final fkRow = await db.customSelect('PRAGMA foreign_keys;').getSingle();
    expect(fkRow.data.values.first, 1);

    final tableRows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table';")
        .get();
    final tables = tableRows.map((r) => r.read<String>('name')).toSet();

    expect(
      tables,
      containsAll({
        'categories',
        'products',
        'packages',
        'product_packages',
        'variant_attributes',
        'variant_attribute_values',
        'product_variants',
        'product_variant_values',
        'product_optional_attributes',
        'people',
        'service_points',
        'point_stocks',
        'movements',
        'reconciliation_snapshots',
        'work_sessions',
        'work_shifts',
        'expense_categories',
        'expenses',
      }),
    );

    final indexRows = await db
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index';")
        .get();
    final indexes = indexRows.map((r) => r.read<String>('name')).toSet();
    expect(
      indexes,
      containsAll({
        'idx_movements_point_created',
        'idx_movements_point_session',
        'idx_movements_point_product',
        'idx_movements_point_person',
        'idx_movements_session_shift',
        'idx_work_sessions_point_closed',
        'idx_work_shifts_session_closed',
        'idx_reconciliation_snapshots_point_created',
        'idx_expenses_point_created',
        'idx_expenses_point_category',
        'idx_expenses_point_session',
        'idx_expenses_point_person',
        'idx_product_variants_product',
        'idx_point_stocks_point_product',
        'idx_point_stocks_point_product_no_variant',
        'idx_point_stocks_point_product_variant',
      }),
    );

    final productCols = await db
        .customSelect('PRAGMA table_info(products);')
        .get();
    expect(
      productCols.map((r) => r.read<String>('name')).toSet(),
      containsAll({'sale_price_cents', 'track_stock_by_variant'}),
    );
    expect(
      productCols.map((r) => r.read<String>('name')).toSet(),
      isNot(contains('package_name')),
    );

    final productCategoryCols = await db
        .customSelect('PRAGMA table_info(categories);')
        .get();
    expect(
      productCategoryCols.map((r) => r.read<String>('name')).toSet(),
      contains('description'),
    );

    // Semillas base de categorías de producto.
    final seededCategories = await db.catalogsDao.getCategories();
    expect(seededCategories.map((c) => c.name).toSet(), {
      'Abarrotes',
      'Accesorios',
      'Bebidas',
      'Botanas',
      'Limpieza',
      'Ropa',
    });
    expect(seededCategories.map((c) => c.code).toSet(), {
      'ABA-001',
      'ACC-001',
      'BEB-001',
      'BOT-001',
      'LIM-001',
      'ROP-001',
    });
    expect(seededCategories.every((c) => c.isActive), isTrue);
    expect(
      seededCategories.every(
        (c) => c.description != null && c.description!.isNotEmpty,
      ),
      isTrue,
    );

    // Semillas base de presentaciones reutilizables.
    final seededPackages = await db.catalogsDao.getPackages();
    expect(seededPackages.map((p) => p.name).toSet(), {
      'Caja',
      'Paquete',
      'Bolsa',
      'Reja',
      'Docena',
    });
    expect(seededPackages.every((p) => p.isActive), isTrue);
    expect(seededPackages.every((p) => p.description != null), isTrue);

    // Semillas base de atributos de variantes.
    final seededAttributes = await db.variantsDao.getVariantAttributes();
    expect(seededAttributes.map((a) => a.name).toSet(), {
      'Color',
      'Talla',
      'Tamaño',
      'Tipo',
    });
    expect(await db.variantsDao.getVariantAttributeValues(), isNotEmpty);

    final movementCols = await db
        .customSelect('PRAGMA table_info(movements);')
        .get();
    expect(
      movementCols.map((r) => r.read<String>('name')).toSet(),
      containsAll({'session_id', 'shift_id', 'variant_id', 'variant_label'}),
    );

    final snapshotCols = await db
        .customSelect('PRAGMA table_info(reconciliation_snapshots);')
        .get();
    expect(
      snapshotCols.map((r) => r.read<String>('name')).toSet(),
      containsAll({'product_id', 'variant_id', 'count_target'}),
    );

    final expenseCols = await db
        .customSelect('PRAGMA table_info(expenses);')
        .get();
    expect(
      expenseCols.map((r) => r.read<String>('name')).toSet(),
      containsAll({
        'concept',
        'amount_cents',
        'category_id',
        'service_point_id',
        'person_id',
        'registered_by_person_id',
        'session_id',
        'note',
        'created_at',
      }),
    );

    final categoryCols = await db
        .customSelect('PRAGMA table_info(expense_categories);')
        .get();
    expect(
      categoryCols.map((r) => r.read<String>('name')).toSet(),
      containsAll({'code', 'name', 'description', 'is_active', 'created_at'}),
    );

    // Semillas de categorías de gasto creadas junto al esquema.
    final seeded = await db.expensesDao.getExpenseCategories();
    expect(seeded.map((c) => c.code).toSet(), {
      'INS-001',
      'TRA-001',
      'SER-001',
      'NOM-001',
      'OTR-001',
    });
    expect(seeded.every((c) => c.isActive), isTrue);
    expect(
      seeded.every((c) => c.description != null && c.description!.isNotEmpty),
      isTrue,
    );

    final category = await db.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'REF-001', name: 'Refrescos'),
    );
    final product = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: category.id,
        sku: 'COCA-001',
        name: 'Coca-Cola 600ml',
        baseUnit: 'pza',
      ),
    );
    final caja = seededPackages.firstWhere((p) => p.name == 'Caja');
    await db.catalogsDao.updateProductPackages(
      UpdateProductPackagesDaoParams(
        productId: product.id,
        packages: [
          ProductPackageDaoItem(
            packageId: caja.id,
            quantityPerPackageThousandths: 24000,
          ),
        ],
      ),
    );
    final person = await db.catalogsDao.insertPerson(
      const CreatePersonDaoParams(name: 'Pedro', alias: 'Pepe'),
    );
    expect(person.canAttend, isTrue);
    final point = await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Feria',
        startDate: DateTime.utc(2026, 12, 30, 14),
      ),
    );

    expect(category.code, 'REF-001');
    expect(product.sku, 'COCA-001');
    expect(person.alias, 'Pepe');
    expect(await db.catalogsDao.getAllProductPackages(), hasLength(1));
    expect(await db.reportsDao.getReconciliationSnapshots(point.id), isEmpty);
    expect(await db.workSessionsDao.getWorkSessions(point.id), isEmpty);
  });

  test('migra de v1 a v2 creando tablas de gastos, índices y semillas', () async {
    final tempDir = await Directory.systemTemp.createTemp('stoko_v1_v2_');
    addTearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });
    final dbFile = File('${tempDir.path}/stoko.db');

    // Prepara un archivo con user_version = 1 y las tablas base v1 existentes.
    final probe = _V1ProbeDatabase(NativeDatabase(dbFile));
    await probe.customStatement(
      'CREATE TABLE categories (id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'code TEXT NOT NULL UNIQUE, name TEXT NOT NULL UNIQUE, '
      'is_active INTEGER NOT NULL DEFAULT 1);',
    );
    await probe.customStatement(
      'CREATE TABLE products (id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'category_id INTEGER NOT NULL, sku TEXT NOT NULL UNIQUE, '
      'name TEXT NOT NULL, base_unit TEXT NOT NULL, '
      'allow_decimals INTEGER NOT NULL DEFAULT 0, '
      'sale_price_cents INTEGER, is_active INTEGER NOT NULL DEFAULT 1);',
    );
    await probe.customStatement(
      'CREATE TABLE point_stocks (id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'service_point_id INTEGER NOT NULL, product_id INTEGER NOT NULL, '
      'warehouse_stock_thousandths INTEGER NOT NULL DEFAULT 0, '
      'sales_stock_thousandths INTEGER NOT NULL DEFAULT 0);',
    );
    await probe.customStatement(
      'CREATE TABLE movements (id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'service_point_id INTEGER NOT NULL, product_id INTEGER NOT NULL, '
      'person_id INTEGER, session_id INTEGER, shift_id INTEGER, '
      'type TEXT NOT NULL, zone TEXT NOT NULL, '
      'quantity_thousandths INTEGER NOT NULL, '
      'is_positive INTEGER NOT NULL DEFAULT 1, total_cost_cents INTEGER, '
      'note TEXT, created_at INTEGER NOT NULL);',
    );
    await probe.customStatement(
      'CREATE TABLE reconciliation_snapshots ('
      'id INTEGER PRIMARY KEY AUTOINCREMENT, '
      'service_point_id INTEGER NOT NULL, category_id INTEGER, '
      'product_id INTEGER, count_target TEXT NOT NULL DEFAULT \'TOTAL\', '
      'scope_label TEXT NOT NULL, base_unit TEXT NOT NULL, '
      'allow_decimals INTEGER NOT NULL DEFAULT 0, '
      'entries_thousandths INTEGER NOT NULL, '
      'sales_thousandths INTEGER NOT NULL, '
      'other_out_thousandths INTEGER NOT NULL, '
      'expected_warehouse_thousandths INTEGER NOT NULL, '
      'expected_sales_thousandths INTEGER NOT NULL, '
      'manual_count_thousandths INTEGER NOT NULL, '
      'difference_thousandths INTEGER NOT NULL, note TEXT, '
      'created_at INTEGER NOT NULL);',
    );
    await probe.customStatement(
      "INSERT INTO categories (code, name, is_active) VALUES ('REF-001', 'Refrescos', 1);",
    );
    await probe.close();

    final migrated = AppDatabase.forTesting(NativeDatabase(dbFile));
    addTearDown(migrated.close);

    final versionRow = await migrated
        .customSelect('PRAGMA user_version;')
        .getSingle();
    expect(versionRow.read<int>('user_version'), 2);

    final tableRows = await migrated
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'table';")
        .get();
    final tables = tableRows.map((r) => r.read<String>('name')).toSet();
    expect(
      tables,
      containsAll({
        'categories',
        'packages',
        'variant_attributes',
        'variant_attribute_values',
        'product_variants',
        'product_variant_values',
        'product_optional_attributes',
        'expense_categories',
        'expenses',
      }),
    );
    final categoryCols = await migrated
        .customSelect('PRAGMA table_info(categories);')
        .get();
    expect(
      categoryCols.map((r) => r.read<String>('name')).toSet(),
      contains('description'),
    );
    expect(await migrated.catalogsDao.getPackages(), hasLength(5));
    expect(await migrated.variantsDao.getVariantAttributes(), hasLength(4));

    final indexRows = await migrated
        .customSelect("SELECT name FROM sqlite_master WHERE type = 'index';")
        .get();
    final indexes = indexRows.map((r) => r.read<String>('name')).toSet();
    expect(
      indexes,
      containsAll({
        'idx_expenses_point_created',
        'idx_expenses_point_category',
        'idx_expenses_point_session',
        'idx_expenses_point_person',
      }),
    );

    // Los datos v1 existentes se conservan intactos.
    final existing = await migrated.catalogsDao.getCategories();
    expect(existing.single.code, 'REF-001');

    final seeded = await migrated.expensesDao.getExpenseCategories();
    expect(seeded, hasLength(5));
  });
}

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';

void main() {
  test('crea el esquema v1 completo con todas las tablas, columnas y foreign keys activas', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    expect(db.schemaVersion, 1);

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
        'product_packages',
        'people',
        'service_points',
        'point_stocks',
        'movements',
        'reconciliation_snapshots',
        'work_sessions',
        'work_shifts',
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
      }),
    );

    final productCols = await db
        .customSelect('PRAGMA table_info(products);')
        .get();
    expect(
      productCols.map((r) => r.read<String>('name')).toSet(),
      contains('sale_price_cents'),
    );

    final movementCols = await db
        .customSelect('PRAGMA table_info(movements);')
        .get();
    expect(
      movementCols.map((r) => r.read<String>('name')).toSet(),
      containsAll({'session_id', 'shift_id'}),
    );

    final snapshotCols = await db
        .customSelect('PRAGMA table_info(reconciliation_snapshots);')
        .get();
    expect(
      snapshotCols.map((r) => r.read<String>('name')).toSet(),
      containsAll({'product_id', 'count_target'}),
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
        packages: const [
          ProductPackageDaoItem(
            name: 'Caja 24',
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
}

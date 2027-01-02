import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/core/utils/uuid_v7.dart';

void main() {
  test('crea el esquema v1 completo con todas las tablas, columnas, índices, foreign keys y semillas', () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);

    expect(db.schemaVersion, 1);
    final versionRow = await db
        .customSelect('PRAGMA user_version;')
        .getSingle();
    expect(versionRow.read<int>('user_version'), 1);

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
        'idx_categories_active_name',
        'idx_expense_categories_active_name',
        'idx_packages_active_name',
        'idx_people_active_name',
        'idx_products_category',
        'idx_products_active_name',
        'idx_product_packages_product',
        'idx_product_packages_package',
        'idx_variant_attributes_active_name',
        'idx_variant_attr_values_attr',
        'idx_product_variant_values_value',
        'idx_product_opt_attrs_product',
        'idx_service_points_status_start',
        'idx_work_shifts_person',
        'idx_movements_variant',
        'idx_reconciliation_snapshots_point_product',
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

    // Semilla base universal de categoría de producto.
    final seededCategories = await db.catalogsDao.getCategories();
    expect(seededCategories.map((c) => c.name).toSet(), {'General'});
    expect(seededCategories.map((c) => c.code).toSet(), {'GEN-001'});
    expect(seededCategories.every((c) => c.isActive && c.isSystem), isTrue);
    expect(seededCategories.every((c) => UuidV7.isValid(c.id)), isTrue);
    expect(
      seededCategories.every(
        (c) => c.description != null && c.description!.isNotEmpty,
      ),
      isTrue,
    );

    // Semilla base universal de presentación reutilizable.
    final seededPackages = await db.catalogsDao.getPackages();
    expect(seededPackages.map((p) => p.name).toSet(), {'Caja'});
    expect(seededPackages.every((p) => p.isActive && p.isSystem), isTrue);
    expect(seededPackages.every((p) => p.description != null), isTrue);

    // Semilla base universal de atributo y valor de variante.
    final seededAttributes = await db.variantsDao.getVariantAttributes();
    expect(seededAttributes.map((a) => a.name).toSet(), {'Tipo'});
    expect(seededAttributes.every((a) => a.isSystem), isTrue);
    final seededValues = await db.variantsDao.getVariantAttributeValues();
    expect(seededValues.map((v) => v.name).toSet(), {'Estándar'});
    expect(seededValues.every((v) => v.isSystem), isTrue);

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

    // Semilla base universal de categoría de gasto.
    final seeded = await db.expensesDao.getExpenseCategories();
    expect(seeded.map((c) => c.code).toSet(), {'SER-001'});
    expect(seeded.every((c) => c.isActive && c.isSystem), isTrue);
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
}

import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/backup/data/repositories/backup_repository_impl.dart';
import 'package:stoko/features/inventory/data/repositories/catalogs_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/category.dart';
import 'package:stoko/features/inventory/domain/entities/package.dart';
import 'package:stoko/features/people/domain/entities/person.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/product_package.dart';
import 'package:stoko/features/inventory/domain/repositories/catalogs_repository.dart';
import 'package:stoko/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/inventory_item.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:stoko/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:stoko/features/reports/domain/entities/reconciliation_row.dart';
import 'package:stoko/features/service_points/data/repositories/service_points_repository_impl.dart';
import 'package:stoko/features/service_points/domain/entities/carry_over_mode.dart';
import 'package:stoko/features/service_points/domain/entities/service_point.dart';
import 'package:stoko/features/service_points/domain/repositories/service_points_repository.dart';

void main() {
  test('flujo completo E2E: catálogos -> punto -> compra -> surtir -> venta -> merma -> cuadre -> arrastre selectivo -> respaldo y restauración .db', () async {
    final tempDir = await Directory.systemTemp.createTemp('stoko_e2e_');
    final dbFile = File(p.join(tempDir.path, 'stoko.db'));
    var db = AppDatabase.forTesting(NativeDatabase(dbFile));
    addTearDown(() async {
      await db.close();
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    final catalogsRepo = CatalogsRepositoryImpl(db.catalogsDao);
    final spRepo = ServicePointsRepositoryImpl(
      servicePointsDao: db.servicePointsDao,
      catalogsDao: db.catalogsDao,
    );
    final invRepo = InventoryRepositoryImpl(
      movementsDao: db.movementsDao,
      servicePointsDao: db.servicePointsDao,
      catalogsDao: db.catalogsDao,
    );
    final reportsRepo = ReportsRepositoryImpl(
      reportsDao: db.reportsDao,
      movementsDao: db.movementsDao,
      servicePointsDao: db.servicePointsDao,
      catalogsDao: db.catalogsDao,
    );
    final registerMovement = RegisterMovementUseCase(invRepo);

    // 1. Catálogos: 2 categorías, 2 productos (uno con 2 presentaciones y uno perecedero a granel) y 1 persona.
    final bebidasCat = (await catalogsRepo.createCategory(
      const CreateCategoryParams(name: 'Bebidas Frías'),
    ) as Success<Category>).value;
    final cocinaCat = (await catalogsRepo.createCategory(
      const CreateCategoryParams(name: 'Cocina'),
    ) as Success<Category>).value;
    final pedro = (await catalogsRepo.createPerson(
      const CreatePersonParams(name: 'Pedro', alias: 'Pete'),
    ) as Success<Person>).value;

    final cajaPaquete = (await catalogsRepo.createPackage(
      const CreatePackageParams(name: 'Caja 24'),
    ) as Success<Package>).value;
    final rejaPaquete = (await catalogsRepo.createPackage(
      const CreatePackageParams(name: 'Reja 8'),
    ) as Success<Package>).value;
    final sodaBase = (await catalogsRepo.createProduct(
      CreateProductParams(
        categoryId: bebidasCat.id,
        name: 'Coca-Cola 600ml',
        baseUnit: 'pza',
      ),
    ) as Success<Product>).value;
    final soda = (await catalogsRepo.updateProductPackages(
      UpdateProductPackagesParams(
        productId: sodaBase.id,
        allowDecimals: false,
        packages: [
          ProductPackage(
            packageId: cajaPaquete.id,
            name: cajaPaquete.name,
            quantityPerPackage: Quantity.fromInt(24),
          ),
          ProductPackage(
            packageId: rejaPaquete.id,
            name: rejaPaquete.name,
            quantityPerPackage: Quantity.fromInt(8),
          ),
        ],
      ),
    ) as Success<Product>).value;
    final tortillas = (await catalogsRepo.createProduct(
      CreateProductParams(
        categoryId: cocinaCat.id,
        name: 'Tortillas',
        baseUnit: 'kg',
        allowDecimals: true,
      ),
    ) as Success<Product>).value;
    expect(tortillas.categoryId, cocinaCat.id);

    // 2. Crear punto Feria Sábado (en cero).
    final saturday = (await spRepo.createServicePoint(
      CreateServicePointParams(
        name: 'Feria Sábado',
        startDate: DateTime(2026, 12, 12, 8),
      ),
    ) as Success<ServicePoint>).value;

    // 3. Comprar 2 Cajas 24 de Coca-Cola ($960.00) y 5.5 kg de Tortillas ($110.00).
    await registerMovement(
      RegisterMovementRequest(
        servicePointId: saturday.id,
        product: soda,
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        inputQuantity: Quantity.fromInt(2),
        usePackage: true,
        selectedPackage: soda.effectivePackages[0],
        totalCost: Money.parse('960.00'),
        createdAt: DateTime(2026, 12, 12, 9),
      ),
    );
    await registerMovement(
      RegisterMovementRequest(
        servicePointId: saturday.id,
        product: tortillas,
        type: MovementType.purchase,
        zone: StockZone.sales,
        inputQuantity: Quantity.parse('5.5'),
        totalCost: Money.parse('110.00'),
        createdAt: DateTime(2026, 12, 12, 9, 5),
      ),
    );

    // 4. Surtir 2 Rejas de 8 (16 pza) de Bodega a Venta -> Bodega=32, Venta=16.
    await registerMovement(
      RegisterMovementRequest(
        servicePointId: saturday.id,
        product: soda,
        type: MovementType.transferToSales,
        zone: StockZone.sales,
        inputQuantity: Quantity.fromInt(2),
        usePackage: true,
        selectedPackage: soda.effectivePackages[1],
        createdAt: DateTime(2026, 12, 12, 10),
      ),
    );

    // 5. Vender 10 pza de Coca-Cola y 1 pza de uso interno a Pedro; 1 pza merma.
    await registerMovement(
      RegisterMovementRequest(
        servicePointId: saturday.id,
        product: soda,
        type: MovementType.sale,
        zone: StockZone.sales,
        inputQuantity: Quantity.fromInt(10),
        createdAt: DateTime(2026, 12, 12, 12),
      ),
    );
    await registerMovement(
      RegisterMovementRequest(
        servicePointId: saturday.id,
        product: soda,
        personId: pedro.id,
        type: MovementType.internalUse,
        zone: StockZone.sales,
        inputQuantity: Quantity.fromInt(1),
        createdAt: DateTime(2026, 12, 12, 13),
      ),
    );
    await registerMovement(
      RegisterMovementRequest(
        servicePointId: saturday.id,
        product: soda,
        type: MovementType.waste,
        zone: StockZone.sales,
        inputQuantity: Quantity.fromInt(1),
        note: 'Botella rota',
        createdAt: DateTime(2026, 12, 12, 14),
      ),
    );

    // 6. Verificar Cuadrante de Cuadre exacto de Feria Sábado.
    // Coca-Cola: 0 + 48 - 10 - 1 - 1 = 36 (Bodega 32 + Venta 4).
    final report = (await reportsRepo.getReconciliationReport(
      servicePointId: saturday.id,
    ) as Success<ReconciliationReport>).value;
    final sodaRow = report.rows.firstWhere((r) => r.product.id == soda.id);
    expect(sodaRow.purchases, Quantity.fromInt(48));
    expect(sodaRow.sales, Quantity.fromInt(10));
    expect(sodaRow.internalUse, Quantity.fromInt(1));
    expect(sodaRow.waste, Quantity.fromInt(1));
    expect(sodaRow.expectedFinal, Quantity.fromInt(36));
    expect(sodaRow.actualFinal, Quantity.fromInt(36));
    expect(sodaRow.isBalanced, isTrue);
    expect(report.totalPurchaseCost, Money.parse('1070.00'));

    // 7. Cerrar Feria Sábado y abrir Feria Domingo arrastrando SOLO Coca-Cola a Bodega (excluyendo tortillas perecederas).
    await spRepo.closeServicePoint(
      CloseServicePointParams(
        id: saturday.id,
        endDate: DateTime(2026, 12, 12, 22),
      ),
    );
    final sunday = (await spRepo.createServicePoint(
      CreateServicePointParams(
        name: 'Feria Domingo',
        startDate: DateTime(2026, 12, 13, 8),
        carryOverMode: CarryOverMode.allToWarehouse,
        originPointId: saturday.id,
        selectedProductIds: {soda.id},
      ),
    ) as Success<ServicePoint>).value;

    final sundayInventory = (await invRepo.getPointInventory(
      sunday.id,
    ) as Success<List<InventoryItem>>).value;
    final sundaySoda = sundayInventory.firstWhere(
      (i) => i.product.id == soda.id,
    );
    final sundayTortillas = sundayInventory.firstWhere(
      (i) => i.product.id == tortillas.id,
    );
    expect(sundaySoda.warehouseStock, Quantity.fromInt(36));
    expect(sundaySoda.salesStock, Quantity.zero);
    expect(sundayTortillas.totalStock, Quantity.zero);

    // 8. Exportar respaldo .db, alterar la base y restaurar verificando todos los datos.
    final backupRepo = BackupRepositoryImpl(
      getDatabase: () => db,
      resolveDatabaseFile: () async => dbFile,
      onDatabaseReopen: () async {
        db = AppDatabase.forTesting(NativeDatabase(dbFile));
      },
    );
    final backupFile = File(p.join(tempDir.path, 'stoko_e2e_backup.db'));
    final exported = await backupRepo.exportBackup(
      destinationPath: backupFile.path,
    );
    expect(exported, isA<Success>());

    // Modificar la base después del respaldo.
    final categoriesBefore = await db.catalogsDao.getCategories();
    await db.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'TMP-001', name: 'Temporal'),
    );
    expect(
      await db.catalogsDao.getCategories(),
      hasLength(categoriesBefore.length + 1),
    );

    // Restaurar respaldo y verificar que vuelve exactamente al estado respaldado.
    final restored = await backupRepo.restoreBackup(backupFile.path);
    expect(restored, isA<Success<void>>());
    expect(
      await db.catalogsDao.getCategories(),
      hasLength(categoriesBefore.length),
    );
    final restoredPoints = await db.servicePointsDao.getServicePoints();
    expect(restoredPoints, hasLength(2));
  });
}

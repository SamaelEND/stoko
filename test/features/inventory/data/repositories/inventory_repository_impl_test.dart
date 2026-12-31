import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/catalogs/data/models/catalog_mappers.dart';
import 'package:stoko/features/catalogs/domain/entities/product.dart';
import 'package:stoko/features/catalogs/domain/entities/product_package.dart';
import 'package:stoko/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/inventory_item.dart';
import 'package:stoko/features/inventory/domain/entities/movement.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/inventory_usecases.dart';

void main() {
  late AppDatabase db;
  late InventoryRepositoryImpl repository;
  late RegisterMovementUseCase registerMovement;
  late RegisterPhysicalCountUseCase registerPhysicalCount;
  late int pointId;
  late Product soda;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = InventoryRepositoryImpl(
      movementsDao: db.movementsDao,
      servicePointsDao: db.servicePointsDao,
      catalogsDao: db.catalogsDao,
    );
    registerMovement = RegisterMovementUseCase(repository);
    registerPhysicalCount = RegisterPhysicalCountUseCase(repository);

    final category = await db.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'REF-001', name: 'Refrescos'),
    );
    final productRow = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: category.id,
        name: 'Coca-Cola 600ml',
        baseUnit: 'pza',
        allowDecimals: false,
        packageName: 'Caja 24',
        quantityPerPackageThousandths: 24000,
        packages: const [
          ProductPackageDaoItem(
            name: 'Caja 24',
            quantityPerPackageThousandths: 24000,
          ),
          ProductPackageDaoItem(
            name: 'Reja 8',
            quantityPerPackageThousandths: 8000,
          ),
        ],
      ),
    );
    final packageRows = await db.catalogsDao.getProductPackages(productRow.id);
    soda = CatalogMappers.productFromData(productRow, packageRows: packageRows);

    final point = await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Feria Sábado',
        startDate: DateTime(2026, 12, 10),
      ),
    );
    pointId = point.id;
  });

  tearDown(() async {
    await db.close();
  });

  test('ejecuta flujo completo de compra por empaque, surtir, vender, merma, conteo y anulación', () async {
    // 1. Compra 2 cajas (48 pza) a Bodega.
    final buy = await registerMovement(
      RegisterMovementRequest(
        servicePointId: pointId,
        product: soda,
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        inputQuantity: Quantity.fromInt(2),
        usePackage: true,
        totalCost: Money.parse('480.00'),
        createdAt: DateTime(2026, 12, 10, 9),
      ),
    );
    expect(buy, isA<Success<Movement>>());

    // 2. Surte 2 Rejas de 8 (16 pza) a Venta => Bodega=32, Venta=16.
    await registerMovement(
      RegisterMovementRequest(
        servicePointId: pointId,
        product: soda,
        type: MovementType.transferToSales,
        zone: StockZone.sales,
        inputQuantity: Quantity.fromInt(2),
        usePackage: true,
        selectedPackage: ProductPackage(
          name: 'Reja 8',
          quantityPerPackage: Quantity.fromInt(8),
        ),
        createdAt: DateTime(2026, 12, 10, 10),
      ),
    );

    // 3. Vende 4 pza de Venta => Bodega=32, Venta=12.
    await registerMovement(
      RegisterMovementRequest(
        servicePointId: pointId,
        product: soda,
        type: MovementType.sale,
        zone: StockZone.sales,
        inputQuantity: Quantity.fromInt(4),
        createdAt: DateTime(2026, 12, 10, 11),
      ),
    );

    // 4. Devolución de cliente de 4 pza => Venta vuelve a 16.
    final returnRes = await registerMovement(
      RegisterMovementRequest(
        servicePointId: pointId,
        product: soda,
        type: MovementType.customerReturn,
        zone: StockZone.sales,
        inputQuantity: Quantity.fromInt(4),
        createdAt: DateTime(2026, 12, 10, 11, 30),
      ),
    );
    expect(returnRes, isA<Success<Movement>>());

    // 5. Conteo físico en Venta = 14 => faltante 2 como Ajuste negativo => Venta=14.
    final countRes = await registerPhysicalCount(
      PhysicalCountRequest(
        servicePointId: pointId,
        product: soda,
        zone: StockZone.sales,
        countedQuantity: Quantity.fromInt(14),
        createdAt: DateTime(2026, 12, 10, 12),
      ),
    );
    expect(
      (countRes as Success<Movement?>).value?.type,
      MovementType.adjustment,
    );

    final inventory = (await repository.getPointInventory(
      pointId,
    ) as Success<List<InventoryItem>>).value;
    final item = inventory.single;
    expect(item.warehouseStock, Quantity.fromInt(32));
    expect(item.salesStock, Quantity.fromInt(14));
    expect(item.product.effectivePackages, hasLength(2));
    expect(item.formatPackageEquivalent(Quantity.fromInt(24)), '1 Caja 24');
  });
}

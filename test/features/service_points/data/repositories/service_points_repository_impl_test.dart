import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/movements_dao.dart';
import 'package:stoko/core/error/failures.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/service_points/data/repositories/service_points_repository_impl.dart';
import 'package:stoko/features/service_points/domain/entities/carry_over_mode.dart';
import 'package:stoko/features/service_points/domain/entities/service_point.dart';
import 'package:stoko/features/service_points/domain/entities/service_point_status.dart';
import 'package:stoko/features/service_points/domain/repositories/service_points_repository.dart';

void main() {
  late AppDatabase db;
  late ServicePointsRepositoryImpl repository;
  late String sodaId;
  late String tortillasId;
  late ServicePoint originPoint;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = ServicePointsRepositoryImpl(
      servicePointsDao: db.servicePointsDao,
      catalogsDao: db.catalogsDao,
    );

    final categories = await db.catalogsDao.getCategories();
    final category = categories.firstWhere((c) => c.code == 'GEN-001');
    final soda = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: category.id,
        name: 'Coca-Cola',
        baseUnit: 'pza',
      ),
    );
    final tortillas = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: category.id,
        name: 'Tortillas',
        baseUnit: 'kg',
        allowDecimals: true,
      ),
    );
    sodaId = soda.id;
    tortillasId = tortillas.id;

    final originRes = await repository.createServicePoint(
      CreateServicePointParams(
        name: 'Punto Origen',
        startDate: DateTime(2026, 12, 1),
      ),
    );
    originPoint = (originRes as Success<ServicePoint>).value;

    // Coca-Cola: compra 10 a Bodega, surte 4 a Venta => Bodega=6, Venta=4 (total 10).
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: originPoint.id,
        productId: sodaId,
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        quantityThousandths: 10000,
        createdAt: DateTime(2026, 12, 1, 9),
      ),
    );
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: originPoint.id,
        productId: sodaId,
        type: MovementType.transferToSales,
        zone: StockZone.sales,
        quantityThousandths: 4000,
        createdAt: DateTime(2026, 12, 1, 10),
      ),
    );
    // Tortillas (perecedero): Bodega=1.5 kg, Venta=1.0 kg (total 2.5 kg).
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: originPoint.id,
        productId: tortillasId,
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        quantityThousandths: 2500,
        createdAt: DateTime(2026, 12, 1, 9),
      ),
    );
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: originPoint.id,
        productId: tortillasId,
        type: MovementType.transferToSales,
        zone: StockZone.sales,
        quantityThousandths: 1000,
        createdAt: DateTime(2026, 12, 1, 10),
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'Modalidad 1 (empezar en cero): no arrastra stock ni movimientos',
    () async {
      final result = await repository.createServicePoint(
        CreateServicePointParams(
          name: 'Punto Cero',
          startDate: DateTime(2026, 12, 2),
          carryOverMode: CarryOverMode.startEmpty,
        ),
      );
      final created = (result as Success<ServicePoint>).value;
      expect(created.originPointId, isNull);

      final stocks = await db.servicePointsDao.getStocksByServicePoint(
        created.id,
      );
      final movements = await db.movementsDao.getMovements(
        MovementFilterDaoParams(servicePointId: created.id),
      );
      expect(stocks, isEmpty);
      expect(movements, isEmpty);
    },
  );

  test('Modalidad 2 (todo a Bodega + arrastre selectivo): suma Bodega+Venta y excluye perecedero desmarcado', () async {
    final result = await repository.createServicePoint(
      CreateServicePointParams(
        name: 'Punto Todo Bodega',
        startDate: DateTime(2026, 12, 2),
        carryOverMode: CarryOverMode.allToWarehouse,
        originPointId: originPoint.id,
        // Solo seleccionamos Coca-Cola; desmarcamos Tortillas (perecedero).
        selectedProductIds: {sodaId},
      ),
    );
    final created = (result as Success<ServicePoint>).value;
    expect(created.originPointId, originPoint.id);

    final stocks = await db.servicePointsDao.getStocksByServicePoint(
      created.id,
    );
    expect(stocks, hasLength(1));
    expect(stocks.single.productId, sodaId);
    expect(stocks.single.warehouseStockThousandths, 10000);
    expect(stocks.single.salesStockThousandths, 0);

    final movements = await db.movementsDao.getMovements(
      MovementFilterDaoParams(servicePointId: created.id),
    );
    expect(movements, hasLength(1));
    expect(movements.single.type, MovementType.initialInventory.dbValue);
    expect(movements.single.zone, StockZone.warehouse.dbValue);
    expect(movements.single.quantityThousandths, 10000);
  });

  test('Modalidad 3 (conservar distribución): replica Bodega y Venta exactos con movimientos por zona', () async {
    final result = await repository.createServicePoint(
      CreateServicePointParams(
        name: 'Punto Tal Cual',
        startDate: DateTime(2026, 12, 2),
        carryOverMode: CarryOverMode.keepDistribution,
        originPointId: originPoint.id,
        selectedProductIds: {sodaId, tortillasId},
      ),
    );
    final created = (result as Success<ServicePoint>).value;

    final sodaStock = await db.servicePointsDao.getProductStock(
      servicePointId: created.id,
      productId: sodaId,
    );
    final tortillasStock = await db.servicePointsDao.getProductStock(
      servicePointId: created.id,
      productId: tortillasId,
    );
    expect(sodaStock!.warehouseStockThousandths, 6000);
    expect(sodaStock.salesStockThousandths, 4000);
    expect(tortillasStock!.warehouseStockThousandths, 1500);
    expect(tortillasStock.salesStockThousandths, 1000);

    final movements = await db.movementsDao.getMovements(
      MovementFilterDaoParams(servicePointId: created.id),
    );
    // 2 productos × 2 zonas con saldo positivo = 4 movimientos INITIAL_INVENTORY.
    expect(movements, hasLength(4));
    expect(
      movements.every((m) => m.type == MovementType.initialInventory.dbValue),
      isTrue,
    );
  });

  test('cierra un punto activo e impide cerrarlo dos veces', () async {
    final closedRes = await repository.closeServicePoint(
      CloseServicePointParams(
        id: originPoint.id,
        endDate: DateTime(2026, 12, 1, 20),
      ),
    );
    expect(closedRes, isA<Success<ServicePoint>>());
    expect(
      (closedRes as Success<ServicePoint>).value.status,
      ServicePointStatus.closed,
    );

    final secondClose = await repository.closeServicePoint(
      CloseServicePointParams(
        id: originPoint.id,
        endDate: DateTime(2026, 12, 1, 21),
      ),
    );
    expect(secondClose, isA<FailureResult<ServicePoint>>());
    expect((secondClose as FailureResult).failure, isA<ValidationFailure>());
  });
}

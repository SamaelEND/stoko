import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/movements_dao.dart';
import 'package:stoko/core/database/daos/reports_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';

void main() {
  late AppDatabase db;
  late ReportsDao reportsDao;
  late int pointId;
  late int sodaCategoryId;
  late int sodaId;
  late int tortillaId;
  late int pedroId;
  late int anaId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    reportsDao = db.reportsDao;

    final sodaCat = await db.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'REF-001', name: 'Refrescos'),
    );
    final tortillaCat = await db.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'TOR-001', name: 'Tortillas'),
    );
    sodaCategoryId = sodaCat.id;

    sodaId = (await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: sodaCat.id,
        name: 'Coca-Cola',
        baseUnit: 'pza',
      ),
    )).id;
    tortillaId = (await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: tortillaCat.id,
        name: 'Tortilla',
        baseUnit: 'kg',
        allowDecimals: true,
      ),
    )).id;
    pedroId = (await db.catalogsDao.insertPerson(
      const CreatePersonDaoParams(name: 'Pedro'),
    )).id;
    anaId = (await db.catalogsDao.insertPerson(
      const CreatePersonDaoParams(name: 'Ana'),
    )).id;
    pointId = (await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Jornada',
        startDate: DateTime(2026, 12, 1),
      ),
    )).id;
  });

  tearDown(() async {
    await db.close();
  });

  group('ReportsDao', () {
    test(
      'agrega cantidades y costos en SQL excluyendo anulados y cuadra saldo',
      () async {
        final now = DateTime(2026, 12, 1, 9);
        final movements = db.movementsDao;

        await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: sodaId,
            type: MovementType.initialInventory,
            zone: StockZone.warehouse,
            quantityThousandths: 10000,
            createdAt: now,
          ),
        );
        await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: sodaId,
            type: MovementType.purchase,
            zone: StockZone.warehouse,
            quantityThousandths: 20000,
            totalCostCents: 25050,
            createdAt: now,
          ),
        );
        final voidedPurchase = await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: sodaId,
            type: MovementType.purchase,
            zone: StockZone.warehouse,
            quantityThousandths: 50000,
            totalCostCents: 99999,
            createdAt: now,
          ),
        );
        await movements.voidMovement(voidedPurchase.id);

        await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: sodaId,
            type: MovementType.sale,
            zone: StockZone.warehouse,
            quantityThousandths: 7000,
            createdAt: now,
          ),
        );
        await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: sodaId,
            personId: pedroId,
            type: MovementType.internalUse,
            zone: StockZone.warehouse,
            quantityThousandths: 2000,
            createdAt: now,
          ),
        );
        await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: sodaId,
            type: MovementType.waste,
            zone: StockZone.warehouse,
            quantityThousandths: 1000,
            createdAt: now,
          ),
        );
        await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: tortillaId,
            type: MovementType.purchase,
            zone: StockZone.warehouse,
            quantityThousandths: 2500,
            totalCostCents: 6000,
            createdAt: now,
          ),
        );

        final sodaTotals = await reportsDao.getMovementTotalsByProduct(
          MovementSummaryFilterDaoParams(
            servicePointId: pointId,
            categoryId: sodaCategoryId,
          ),
        );

        int sumOf(MovementType type) => sodaTotals
            .where((row) => row.type == type)
            .fold(0, (acc, row) => acc + row.totalQuantityThousandths);

        final purchaseCostCents = sodaTotals
            .where((row) => row.type == MovementType.purchase)
            .fold(0, (acc, row) => acc + row.totalCostCents);

        expect(sumOf(MovementType.initialInventory), 10000);
        expect(sumOf(MovementType.purchase), 20000);
        expect(purchaseCostCents, 25050);
        expect(sumOf(MovementType.sale), 7000);
        expect(sumOf(MovementType.internalUse), 2000);
        expect(sumOf(MovementType.waste), 1000);

        final finalStock = await db.servicePointsDao.getProductStock(
          servicePointId: pointId,
          productId: sodaId,
        );
        final computedFinal =
            sumOf(MovementType.initialInventory) +
            sumOf(MovementType.purchase) -
            sumOf(MovementType.sale) -
            sumOf(MovementType.internalUse) -
            sumOf(MovementType.waste);

        expect(
          computedFinal,
          finalStock!.warehouseStockThousandths +
              finalStock.salesStockThousandths,
        );
      },
    );

    test(
      'agrupa consumo interno por persona excluyendo anulados y ventas',
      () async {
        final now = DateTime(2026, 12, 1, 12);
        final movements = db.movementsDao;

        await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: sodaId,
            personId: pedroId,
            type: MovementType.internalUse,
            zone: StockZone.sales,
            quantityThousandths: 2000,
            createdAt: now,
          ),
        );
        await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: sodaId,
            personId: pedroId,
            type: MovementType.internalUse,
            zone: StockZone.sales,
            quantityThousandths: 3000,
            createdAt: now,
          ),
        );
        final voided = await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: sodaId,
            personId: anaId,
            type: MovementType.internalUse,
            zone: StockZone.sales,
            quantityThousandths: 4000,
            createdAt: now,
          ),
        );
        await movements.voidMovement(voided.id);
        await movements.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: sodaId,
            personId: anaId,
            type: MovementType.sale,
            zone: StockZone.sales,
            quantityThousandths: 1000,
            createdAt: now,
          ),
        );

        final allConsumption = await reportsDao.getConsumptionByPerson(
          servicePointId: pointId,
        );
        final pedroOnly = await reportsDao.getConsumptionByPerson(
          servicePointId: pointId,
          personId: pedroId,
        );

        expect(allConsumption, [
          PersonConsumptionRow(
            personId: pedroId,
            productId: sodaId,
            totalQuantityThousandths: 5000,
          ),
        ]);
        expect(pedroOnly, allConsumption);
      },
    );
  });
}

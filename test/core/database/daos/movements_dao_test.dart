import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/movements_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';

void main() {
  late AppDatabase db;
  late MovementsDao dao;
  late int pointId;
  late int productId;
  late int personId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    dao = db.movementsDao;

    final category = await db.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'REF-001', name: 'Refrescos'),
    );
    final product = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: category.id,
        name: 'Coca-Cola',
        baseUnit: 'pza',
      ),
    );
    final person = await db.catalogsDao.insertPerson(
      const CreatePersonDaoParams(name: 'Pedro'),
    );
    final point = await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Punto 1',
        startDate: DateTime(2026, 12, 1, 8),
      ),
    );

    pointId = point.id;
    productId = product.id;
    personId = person.id;
  });

  tearDown(() async {
    await db.close();
  });

  Future<({int warehouse, int sales})> currentStock() async {
    final stock = await db.servicePointsDao.getProductStock(
      servicePointId: pointId,
      productId: productId,
    );
    return (
      warehouse: stock?.warehouseStockThousandths ?? 0,
      sales: stock?.salesStockThousandths ?? 0,
    );
  }

  group('MovementsDao', () {
    test(
      'aplica los 8 tipos de movimiento con precisión en milésimas',
      () async {
        final baseTime = DateTime(2026, 12, 1, 9);

        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.initialInventory,
            zone: StockZone.warehouse,
            quantityThousandths: 10000,
            createdAt: baseTime,
          ),
        );
        expect(await currentStock(), (warehouse: 10000, sales: 0));

        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.purchase,
            zone: StockZone.warehouse,
            quantityThousandths: 24000,
            totalCostCents: 36000,
            createdAt: baseTime.add(const Duration(minutes: 5)),
          ),
        );
        expect(await currentStock(), (warehouse: 34000, sales: 0));

        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.transferToSales,
            zone: StockZone.sales,
            quantityThousandths: 15000,
            createdAt: baseTime.add(const Duration(minutes: 10)),
          ),
        );
        expect(await currentStock(), (warehouse: 19000, sales: 15000));

        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.returnToWarehouse,
            zone: StockZone.warehouse,
            quantityThousandths: 3000,
            createdAt: baseTime.add(const Duration(minutes: 15)),
          ),
        );
        expect(await currentStock(), (warehouse: 22000, sales: 12000));

        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.sale,
            zone: StockZone.sales,
            quantityThousandths: 5000,
            createdAt: baseTime.add(const Duration(minutes: 20)),
          ),
        );
        expect(await currentStock(), (warehouse: 22000, sales: 7000));

        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            personId: personId,
            type: MovementType.internalUse,
            zone: StockZone.sales,
            quantityThousandths: 2000,
            createdAt: baseTime.add(const Duration(minutes: 25)),
          ),
        );
        expect(await currentStock(), (warehouse: 22000, sales: 5000));

        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.waste,
            zone: StockZone.warehouse,
            quantityThousandths: 1000,
            createdAt: baseTime.add(const Duration(minutes: 30)),
          ),
        );
        expect(await currentStock(), (warehouse: 21000, sales: 5000));

        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.adjustment,
            zone: StockZone.sales,
            quantityThousandths: 500,
            isPositive: true,
            createdAt: baseTime.add(const Duration(minutes: 35)),
          ),
        );
        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.adjustment,
            zone: StockZone.warehouse,
            quantityThousandths: 250,
            isPositive: false,
            createdAt: baseTime.add(const Duration(minutes: 40)),
          ),
        );
        expect(await currentStock(), (warehouse: 20750, sales: 5500));
      },
    );

    test(
      'anula un movimiento y revierte exactamente su impacto en stock',
      () async {
        final now = DateTime(2026, 12, 1, 10);
        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.purchase,
            zone: StockZone.warehouse,
            quantityThousandths: 10000,
            createdAt: now,
          ),
        );
        final transfer = await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.transferToSales,
            zone: StockZone.sales,
            quantityThousandths: 4000,
            createdAt: now.add(const Duration(minutes: 1)),
          ),
        );
        expect(await currentStock(), (warehouse: 6000, sales: 4000));

        final voided = await dao.voidMovement(transfer.id);
        expect(voided.isVoided, isTrue);
        expect(await currentStock(), (warehouse: 10000, sales: 0));

        await expectLater(
          () => dao.voidMovement(transfer.id),
          throwsA(isA<StateError>()),
        );
      },
    );

    test('impide anular movimientos cuando el punto está cerrado', () async {
      final movement = await dao.recordMovement(
        RecordMovementDaoParams(
          servicePointId: pointId,
          productId: productId,
          type: MovementType.purchase,
          zone: StockZone.warehouse,
          quantityThousandths: 5000,
          createdAt: DateTime(2026, 12, 1, 10),
        ),
      );
      await db.servicePointsDao.closeServicePoint(
        CloseServicePointDaoParams(
          id: pointId,
          endDate: DateTime(2026, 12, 1, 20),
        ),
      );

      await expectLater(
        () => dao.voidMovement(movement.id),
        throwsA(isA<StateError>()),
      );
    });

    test('impide registrar movimientos cuando el punto está cerrado', () async {
      await db.servicePointsDao.closeServicePoint(
        CloseServicePointDaoParams(
          id: pointId,
          endDate: DateTime(2026, 12, 1, 20),
        ),
      );

      await expectLater(
        () => dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.purchase,
            zone: StockZone.warehouse,
            quantityThousandths: 5000,
            createdAt: DateTime(2026, 12, 1, 21),
          ),
        ),
        throwsA(isA<StateError>()),
      );

      expect(await currentStock(), (warehouse: 0, sales: 0));
      final recorded = await dao.getMovements(
        MovementFilterDaoParams(servicePointId: pointId),
      );
      expect(recorded, isEmpty);
    });

    test('rechaza cantidades no positivas y puntos inexistentes', () async {
      expect(
        () => dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.purchase,
            zone: StockZone.warehouse,
            quantityThousandths: 0,
            createdAt: DateTime(2026, 12, 1),
          ),
        ),
        throwsArgumentError,
      );

      await expectLater(
        () => dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: 999,
            productId: productId,
            type: MovementType.purchase,
            zone: StockZone.warehouse,
            quantityThousandths: 1000,
            createdAt: DateTime(2026, 12, 1),
          ),
        ),
        throwsA(isA<StateError>()),
      );
    });

    test(
      'filtra movimientos por tipo, persona, anulados y rango de fechas',
      () async {
        final t0 = DateTime(2026, 12, 1, 8);
        final m1 = await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            personId: personId,
            type: MovementType.internalUse,
            zone: StockZone.sales,
            quantityThousandths: 1000,
            createdAt: t0,
          ),
        );
        await dao.recordMovement(
          RecordMovementDaoParams(
            servicePointId: pointId,
            productId: productId,
            type: MovementType.sale,
            zone: StockZone.sales,
            quantityThousandths: 2000,
            createdAt: t0.add(const Duration(hours: 2)),
          ),
        );
        await dao.voidMovement(m1.id);

        final onlyActive = await dao.getMovements(
          MovementFilterDaoParams(
            servicePointId: pointId,
            includeVoided: false,
          ),
        );
        final byPerson = await dao.getMovements(
          MovementFilterDaoParams(servicePointId: pointId, personId: personId),
        );
        final byDate = await dao.getMovements(
          MovementFilterDaoParams(
            servicePointId: pointId,
            fromDate: t0.add(const Duration(hours: 1)),
          ),
        );

        expect(onlyActive.length, 1);
        expect(onlyActive.first.type, MovementType.sale.dbValue);
        expect(byPerson.map((m) => m.id), [m1.id]);
        expect(byDate.length, 1);
        expect(byDate.first.type, MovementType.sale.dbValue);
      },
    );

    test('anula parcialmente una venta, revierte solo esa cantidad y registra fila anulada en bitácora', () async {
      final t0 = DateTime(2026, 12, 1, 9);
      await dao.recordMovement(
        RecordMovementDaoParams(
          servicePointId: pointId,
          productId: productId,
          type: MovementType.purchase,
          zone: StockZone.sales,
          quantityThousandths: 10000,
          createdAt: t0,
        ),
      );
      final sale = await dao.recordMovement(
        RecordMovementDaoParams(
          servicePointId: pointId,
          productId: productId,
          type: MovementType.sale,
          zone: StockZone.sales,
          quantityThousandths: 3000,
          totalCostCents: 9000,
          createdAt: t0.add(const Duration(minutes: 10)),
        ),
      );
      expect(await currentStock(), (warehouse: 0, sales: 7000));

      // Anular solo 1 de las 3 piezas vendidas.
      final voided = await dao.voidMovement(
        sale.id,
        quantityThousandths: 1000,
        reason: 'Cliente devolvió 1 pieza',
        voidedAt: t0.add(const Duration(minutes: 20)),
      );

      // El stock recupera exactamente 1 pieza (7 -> 8).
      expect(await currentStock(), (warehouse: 0, sales: 8000));

      // La venta original queda vigente con 2 piezas y $60.00 proporcionales.
      final remaining = await dao.getMovementById(sale.id);
      expect(remaining?.isVoided, isFalse);
      expect(remaining?.quantityThousandths, 2000);
      expect(remaining?.totalCostCents, 6000);

      // El registro de anulación parcial queda en bitácora con isVoided = true, 1 pieza y $30.00.
      expect(voided.id, isNot(sale.id));
      expect(voided.isVoided, isTrue);
      expect(voided.quantityThousandths, 1000);
      expect(voided.totalCostCents, 3000);
      expect(voided.note, contains('Anulación parcial'));
      expect(voided.note, contains('Cliente devolvió 1 pieza'));

      // Rechaza anular más de lo restante (ahora máximo 2 piezas).
      await expectLater(
        () => dao.voidMovement(sale.id, quantityThousandths: 3000),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('anula parcialmente una venta, revierte solo esa cantidad y registra fila anulada en bitácora', () async {
      final t0 = DateTime(2026, 12, 1, 9);
      await dao.recordMovement(
        RecordMovementDaoParams(
          servicePointId: pointId,
          productId: productId,
          type: MovementType.purchase,
          zone: StockZone.sales,
          quantityThousandths: 10000,
          createdAt: t0,
        ),
      );
      final sale = await dao.recordMovement(
        RecordMovementDaoParams(
          servicePointId: pointId,
          productId: productId,
          type: MovementType.sale,
          zone: StockZone.sales,
          quantityThousandths: 3000,
          totalCostCents: 9000,
          createdAt: t0.add(const Duration(minutes: 10)),
        ),
      );
      expect(await currentStock(), (warehouse: 0, sales: 7000));

      // Anular solo 1 de las 3 piezas vendidas.
      final voided = await dao.voidMovement(
        sale.id,
        quantityThousandths: 1000,
        reason: 'Cliente devolvió 1 pieza',
        voidedAt: t0.add(const Duration(minutes: 20)),
      );

      // El stock recupera exactamente 1 pieza (7 -> 8).
      expect(await currentStock(), (warehouse: 0, sales: 8000));

      // La venta original queda vigente con 2 piezas y $60.00 proporcionales.
      final remaining = await dao.getMovementById(sale.id);
      expect(remaining?.isVoided, isFalse);
      expect(remaining?.quantityThousandths, 2000);
      expect(remaining?.totalCostCents, 6000);

      // El registro de anulación parcial queda en bitácora con isVoided = true, 1 pieza y $30.00.
      expect(voided.id, isNot(sale.id));
      expect(voided.isVoided, isTrue);
      expect(voided.quantityThousandths, 1000);
      expect(voided.totalCostCents, 3000);
      expect(voided.note, contains('Anulación parcial'));
      expect(voided.note, contains('Cliente devolvió 1 pieza'));

      // Rechaza anular más de lo restante (ahora máximo 2 piezas).
      await expectLater(
        () => dao.voidMovement(sale.id, quantityThousandths: 3000),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/movements_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/money.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:stoko/features/reports/domain/entities/movement_log_entry.dart';
import 'package:stoko/features/reports/domain/entities/person_consumption_summary.dart';
import 'package:stoko/features/reports/domain/entities/reconciliation_row.dart';
import 'package:stoko/features/reports/domain/repositories/reports_repository.dart';

void main() {
  late AppDatabase db;
  late ReportsRepositoryImpl repository;
  late int pointId;
  late int sodaId;
  late int tortillasId;
  late int pedroId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repository = ReportsRepositoryImpl(
      reportsDao: db.reportsDao,
      movementsDao: db.movementsDao,
      servicePointsDao: db.servicePointsDao,
      catalogsDao: db.catalogsDao,
    );

    final cat = await db.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'REF-001', name: 'Refrescos'),
    );
    final soda = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: cat.id,
        name: 'Coca-Cola',
        baseUnit: 'pza',
      ),
    );
    final tortillas = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: cat.id,
        name: 'Tortillas',
        baseUnit: 'kg',
        allowDecimals: true,
      ),
    );
    final pedro = await db.catalogsDao.insertPerson(
      const CreatePersonDaoParams(name: 'Pedro Hernández', alias: 'Pete'),
    );
    final point = await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Tianguis Domingo',
        startDate: DateTime(2026, 12, 12),
      ),
    );

    pointId = point.id;
    sodaId = soda.id;
    tortillasId = tortillas.id;
    pedroId = pedro.id;

    // Coca-Cola: Inicial 10 + Compra 20 ($250.50) - Venta 8 - Uso interno 5 (Pedro) - Merma 1 + Ajuste(-2) = 14.
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: sodaId,
        type: MovementType.initialInventory,
        zone: StockZone.warehouse,
        quantityThousandths: 10000,
        createdAt: DateTime(2026, 12, 12, 8),
      ),
    );
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: sodaId,
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        quantityThousandths: 20000,
        totalCostCents: 25050,
        createdAt: DateTime(2026, 12, 12, 9),
      ),
    );
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: sodaId,
        type: MovementType.transferToSales,
        zone: StockZone.sales,
        quantityThousandths: 15000,
        createdAt: DateTime(2026, 12, 12, 9, 30),
      ),
    );
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: sodaId,
        type: MovementType.sale,
        zone: StockZone.sales,
        quantityThousandths: 8000,
        createdAt: DateTime(2026, 12, 12, 11),
      ),
    );
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: sodaId,
        personId: pedroId,
        type: MovementType.internalUse,
        zone: StockZone.sales,
        quantityThousandths: 5000,
        createdAt: DateTime(2026, 12, 12, 12),
      ),
    );
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: sodaId,
        type: MovementType.waste,
        zone: StockZone.sales,
        quantityThousandths: 1000,
        createdAt: DateTime(2026, 12, 12, 13),
      ),
    );
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: sodaId,
        type: MovementType.adjustment,
        zone: StockZone.warehouse,
        quantityThousandths: 2000,
        isPositive: false,
        note: 'Conteo físico',
        createdAt: DateTime(2026, 12, 12, 14),
      ),
    );
    // Venta anulada no debe afectar el cuadre ni el total.
    final voidedSale = await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: sodaId,
        type: MovementType.sale,
        zone: StockZone.sales,
        quantityThousandths: 1000,
        createdAt: DateTime(2026, 12, 12, 14, 30),
      ),
    );
    await db.movementsDao.voidMovement(voidedSale.id);

    // Tortillas decimales: Compra 2.5 kg ($50.00), Venta 0.75 kg => Final 1.75 kg.
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: tortillasId,
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        quantityThousandths: 2500,
        totalCostCents: 5000,
        createdAt: DateTime(2026, 12, 12, 9),
      ),
    );
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: tortillasId,
        type: MovementType.sale,
        zone: StockZone.warehouse,
        quantityThousandths: 750,
        createdAt: DateTime(2026, 12, 12, 12),
      ),
    );
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'Cuadrante de Cuadre verifica ecuación exacta y total de compras',
    () async {
      final result = await repository.getReconciliationReport(
        servicePointId: pointId,
      );
      expect(result, isA<Success<ReconciliationReport>>());
      final report = (result as Success<ReconciliationReport>).value;

      expect(report.allBalanced, isTrue);
      expect(report.totalPurchaseCost, Money.parse('300.50'));

      final sodaRow = report.rows.firstWhere((r) => r.product.id == sodaId);
      expect(sodaRow.initialStock, Quantity.fromInt(10));
      expect(sodaRow.purchases, Quantity.fromInt(20));
      expect(sodaRow.netAdjustments, Quantity.fromInt(-2));
      expect(sodaRow.sales, Quantity.fromInt(8));
      expect(sodaRow.internalUse, Quantity.fromInt(5));
      expect(sodaRow.waste, Quantity.fromInt(1));
      expect(sodaRow.expectedFinal, Quantity.fromInt(14));
      expect(sodaRow.actualFinal, Quantity.fromInt(14));
      expect(sodaRow.isBalanced, isTrue);

      final tortillaRow = report.rows.firstWhere(
        (r) => r.product.id == tortillasId,
      );
      expect(tortillaRow.actualFinal, Quantity.parse('1.75'));
      expect(tortillaRow.isBalanced, isTrue);
    },
  );

  test('Consumo por Personal agrupa uso interno excluyendo anulados', () async {
    final result = await repository.getConsumptionByPerson(
      servicePointId: pointId,
    );
    final summaries = (result as Success<List<PersonConsumptionSummary>>).value;
    expect(summaries, hasLength(1));
    expect(summaries.single.person.alias, 'Pete');
    expect(summaries.single.items.single.quantity, Quantity.fromInt(5));
  });

  test(
    'Bitácora filtra por persona y excluye anulados cuando se solicita',
    () async {
      final byPerson = await repository.getMovementLog(
        MovementLogFilterParams(
          servicePointId: pointId,
          personId: pedroId,
          includeVoided: false,
        ),
      );
      final entries = (byPerson as Success<List<MovementLogEntry>>).value;
      expect(entries, hasLength(1));
      expect(entries.single.movement.type, MovementType.internalUse);
    },
  );
}

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/movements_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:stoko/features/reports/domain/entities/reconciliation_row.dart';

void main() {
  late AppDatabase db;
  late ReportsRepositoryImpl reportsRepo;
  late int pointId;
  late int productId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    reportsRepo = ReportsRepositoryImpl(
      reportsDao: db.reportsDao,
      movementsDao: db.movementsDao,
      servicePointsDao: db.servicePointsDao,
      catalogsDao: db.catalogsDao,
    );

    final category = await db.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'GOR', name: 'Gorras'),
    );
    final product = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: category.id,
        sku: 'GOR-001',
        name: 'Gorra Negra',
        baseUnit: 'pza',
        allowDecimals: false,
      ),
    );
    productId = product.id;

    final point = await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Local Centro',
        startDate: DateTime.utc(2026, 12, 1),
      ),
    );
    pointId = point.id;

    // Stock inicial de 10 pzas en Venta.
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.purchase,
        zone: StockZone.sales,
        quantityThousandths: 10000,
        createdAt: DateTime.utc(2026, 12, 1, 9),
      ),
    );
  });

  tearDown(() => db.close());

  test('anular venta con sendToWaste registra merma atómica y mantiene el cuadre exacto', () async {
    final sale = await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.sale,
        zone: StockZone.sales,
        quantityThousandths: 3000,
        createdAt: DateTime.utc(2026, 12, 1, 10),
      ),
    );

    // Anulación parcial de 1 pza enviada a merma.
    await db.movementsDao.voidMovement(
      sale.id,
      reason: 'Gorra manchada',
      quantityThousandths: 1000,
      sendToWaste: true,
      voidedAt: DateTime.utc(2026, 12, 1, 11),
    );

    final stock = await db.servicePointsDao.getProductStock(
      servicePointId: pointId,
      productId: productId,
    );
    // 10 iniciales - 3 vendidas + 1 revertida - 1 merma = 7 pzas.
    expect(stock!.salesStockThousandths, 7000);

    final reportResult = await reportsRepo.getReconciliationReport(
      servicePointId: pointId,
    );
    final report = (reportResult as Success<ReconciliationReport>).value;
    final row = report.rows.single;
    expect(row.sales, Quantity.fromInt(2));
    expect(row.waste, Quantity.fromInt(1));
    expect(row.actualSales, Quantity.fromInt(7));
    expect(row.isBalanced, isTrue);
  });

  test('devolución de cliente a stock y a merma mantienen stock y Cuadrante de Cuadre balanceados', () async {
    // Vendemos 4 piezas (quedan 6).
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.sale,
        zone: StockZone.sales,
        quantityThousandths: 4000,
        createdAt: DateTime.utc(2026, 12, 1, 10),
      ),
    );

    // Devolución de 1 pieza en buen estado (regresa a stock -> quedan 7).
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.customerReturn,
        zone: StockZone.sales,
        quantityThousandths: 1000,
        note: 'Cambio de talla',
        createdAt: DateTime.utc(2026, 12, 2, 10),
      ),
    );

    // Devolución de 1 pieza dañada (mandar a merma -> quedan 7, merma = 1).
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.customerReturn,
        zone: StockZone.sales,
        quantityThousandths: 1000,
        sendToWaste: true,
        note: 'Visera rota',
        createdAt: DateTime.utc(2026, 12, 2, 11),
      ),
    );

    final stock = await db.servicePointsDao.getProductStock(
      servicePointId: pointId,
      productId: productId,
    );
    expect(stock!.salesStockThousandths, 7000);

    final reportResult = await reportsRepo.getReconciliationReport(
      servicePointId: pointId,
    );
    final report = (reportResult as Success<ReconciliationReport>).value;
    final row = report.rows.single;
    // 4 ventas - 2 devoluciones = 2 ventas netas; 1 merma; esperado = 10 - 2 - 1 = 7.
    expect(row.sales, Quantity.fromInt(2));
    expect(row.waste, Quantity.fromInt(1));
    expect(row.actualSales, Quantity.fromInt(7));
    expect(row.isBalanced, isTrue);
  });

  test(
    'CatalogsDao persiste y actualiza salePriceCents en centavos exactos',
    () async {
      final created = await db.catalogsDao.getProductById(productId);
      expect(created!.salePriceCents, isNull);

      final updated = await db.catalogsDao.updateProduct(
        UpdateProductDaoParams(
          id: created.id,
          categoryId: created.categoryId,
          sku: created.sku,
          name: created.name,
          baseUnit: created.baseUnit,
          allowDecimals: created.allowDecimals,
          salePriceCents: 15050,
          isActive: created.isActive,
        ),
      );
      expect(updated, isTrue);

      final reloaded = await db.catalogsDao.getProductById(productId);
      expect(reloaded!.salePriceCents, 15050);
    },
  );
}

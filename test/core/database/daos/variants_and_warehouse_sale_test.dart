import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stoko/core/database/app_database.dart';
import 'package:stoko/core/database/daos/catalogs_dao.dart';
import 'package:stoko/core/database/daos/movements_dao.dart';
import 'package:stoko/core/database/daos/service_points_dao.dart';
import 'package:stoko/core/database/daos/variants_dao.dart';
import 'package:stoko/core/error/result.dart';
import 'package:stoko/core/value_objects/quantity.dart';
import 'package:stoko/features/inventory/domain/entities/product.dart';
import 'package:stoko/features/inventory/domain/entities/product_package.dart';
import 'package:stoko/features/inventory/domain/entities/product_variant.dart';
import 'package:stoko/features/inventory/data/repositories/inventory_repository_impl.dart';
import 'package:stoko/features/inventory/domain/entities/movement_type.dart';
import 'package:stoko/features/inventory/domain/entities/stock_zone.dart';
import 'package:stoko/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:stoko/features/inventory/domain/usecases/inventory_usecases.dart';
import 'package:stoko/features/reports/data/repositories/reports_repository_impl.dart';
import 'package:stoko/features/reports/domain/entities/reconciliation_row.dart';

void main() {
  late AppDatabase db;
  late String pointId;
  late String productId;

  setUp(() async {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    final category = await db.catalogsDao.insertCategory(
      const CreateCategoryDaoParams(code: 'GOR-001', name: 'Gorras'),
    );
    final product = await db.catalogsDao.insertProduct(
      CreateProductDaoParams(
        categoryId: category.id,
        sku: 'GOR-PLA-001',
        name: 'Gorra Plana',
        baseUnit: 'pza',
      ),
    );
    final point = await db.servicePointsDao.insertServicePoint(
      CreateServicePointDaoParams(
        name: 'Local Centro',
        startDate: DateTime.utc(2026, 12, 30),
      ),
    );
    pointId = point.id;
    productId = product.id;
  });

  tearDown(() async {
    await db.close();
  });

  test(
    'guarda variantes con stock independiente y registra ventas por variante',
    () async {
      final colorAttr = await db.variantsDao.insertVariantAttribute(
        const CreateVariantAttributeDaoParams(name: 'Color'),
      );
      final negro = await db.variantsDao.insertVariantAttributeValue(
        CreateVariantAttributeValueDaoParams(
          attributeId: colorAttr.id,
          name: 'Negro',
        ),
      );
      final azul = await db.variantsDao.insertVariantAttributeValue(
        CreateVariantAttributeValueDaoParams(
          attributeId: colorAttr.id,
          name: 'Azul',
        ),
      );

      final saved = await db.variantsDao.saveProductVariants(
        SaveProductVariantsDaoParams(
          productId: productId,
          trackStockByVariant: true,
          variants: [
            ProductVariantDaoItem(
              sku: 'GOR-PLA-NEG-001',
              label: 'Abierta · Negro',
              salePriceCents: 25000,
              attributeValueIds: [negro.id],
            ),
            ProductVariantDaoItem(
              sku: 'GOR-PLA-AZU-002',
              label: 'Cerrada · Azul',
              salePriceCents: 28000,
              attributeValueIds: [azul.id],
            ),
          ],
        ),
      );
      expect(saved, hasLength(2));

      final vNegro = saved.firstWhere((v) => v.sku == 'GOR-PLA-NEG-001');
      final vAzul = saved.firstWhere((v) => v.sku == 'GOR-PLA-AZU-002');

      // Compra 4 piezas de Negro en Venta y 2 de Azul en Bodega.
      await db.movementsDao.recordMovement(
        RecordMovementDaoParams(
          servicePointId: pointId,
          productId: productId,
          variantId: vNegro.id,
          variantLabel: vNegro.label,
          stockVariantId: vNegro.id,
          type: MovementType.purchase,
          zone: StockZone.sales,
          quantityThousandths: 4000,
          createdAt: DateTime.utc(2026, 12, 30, 10),
        ),
      );
      await db.movementsDao.recordMovement(
        RecordMovementDaoParams(
          servicePointId: pointId,
          productId: productId,
          variantId: vAzul.id,
          variantLabel: vAzul.label,
          stockVariantId: vAzul.id,
          type: MovementType.purchase,
          zone: StockZone.warehouse,
          quantityThousandths: 2000,
          createdAt: DateTime.utc(2026, 12, 30, 10, 5),
        ),
      );

      final saleMovements = await db.movementsDao.recordSale(
        RecordSaleDaoParams(
          servicePointId: pointId,
          lines: [
            RecordSaleLineDaoParams(
              productId: productId,
              variantId: vNegro.id,
              variantLabel: vNegro.label,
              stockVariantId: vNegro.id,
              quantityThousandths: 1000,
              totalCostCents: 25000,
            ),
          ],
          createdAt: DateTime.utc(2026, 12, 30, 11),
        ),
      );

      expect(saleMovements.single.variantId, vNegro.id);
      expect(saleMovements.single.variantLabel, 'Abierta · Negro');

      final stockNegro = await db.servicePointsDao.getProductStock(
        servicePointId: pointId,
        productId: productId,
        variantId: vNegro.id,
      );
      final stockAzul = await db.servicePointsDao.getProductStock(
        servicePointId: pointId,
        productId: productId,
        variantId: vAzul.id,
      );
      expect(stockNegro!.salesStockThousandths, 3000);
      expect(stockAzul!.warehouseStockThousandths, 2000);
    },
  );

  test('recordSale traspasa automáticamente el faltante desde Bodega y falla si supera ambos', () async {
    // 2 en Venta + 5 en Bodega = 7 totales.
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.purchase,
        zone: StockZone.sales,
        quantityThousandths: 2000,
        createdAt: DateTime.utc(2026, 12, 30, 9),
      ),
    );
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        quantityThousandths: 5000,
        createdAt: DateTime.utc(2026, 12, 30, 9, 5),
      ),
    );

    // Vende 4 pzas: debe traspasar automáticamente 2 de Bodega y registrar SALE de 4.
    await db.movementsDao.recordSale(
      RecordSaleDaoParams(
        servicePointId: pointId,
        lines: [
          RecordSaleLineDaoParams(
            productId: productId,
            quantityThousandths: 4000,
            totalCostCents: 100000,
          ),
        ],
        createdAt: DateTime.utc(2026, 12, 30, 10),
      ),
    );

    final stock = await db.servicePointsDao.getProductStock(
      servicePointId: pointId,
      productId: productId,
    );
    expect(stock!.salesStockThousandths, 0);
    expect(stock.warehouseStockThousandths, 3000);

    final allMovements = await db.movementsDao.getMovements(
      MovementFilterDaoParams(servicePointId: pointId),
    );
    final autoTransfer = allMovements.where(
      (m) => m.type == MovementType.transferToSales.dbValue,
    );
    expect(autoTransfer, hasLength(1));
    expect(autoTransfer.single.quantityThousandths, 2000);

    // Intentar vender 4 más (solo quedan 3 en Bodega) debe fallar atómicamente.
    expect(
      () => db.movementsDao.recordSale(
        RecordSaleDaoParams(
          servicePointId: pointId,
          lines: [
            RecordSaleLineDaoParams(
              productId: productId,
              quantityThousandths: 4000,
              totalCostCents: 100000,
            ),
          ],
          createdAt: DateTime.utc(2026, 12, 30, 11),
        ),
      ),
      throwsA(isA<StateError>()),
    );
  });

  test('reparte stock general a variante, guarda atributos opcionales y cuadra Corte con Existencias', () async {
    final colorAttr = await db.variantsDao.insertVariantAttribute(
      const CreateVariantAttributeDaoParams(name: 'Color'),
    );
    final tallaAttr = await db.variantsDao.insertVariantAttribute(
      const CreateVariantAttributeDaoParams(name: 'Talla'),
    );

    final saved = await db.variantsDao.saveProductVariants(
      SaveProductVariantsDaoParams(
        productId: productId,
        trackStockByVariant: true,
        optionalAttributeIds: [colorAttr.id, tallaAttr.id],
        variants: const [
          ProductVariantDaoItem(sku: 'GOR-CHO-ABI-001', label: 'Abierta'),
          ProductVariantDaoItem(sku: 'GOR-CHO-CER-002', label: 'Cerrada'),
        ],
      ),
    );
    expect(
      await db.variantsDao.getOptionalAttributeIdsForProduct(productId),
      containsAll([colorAttr.id, tallaAttr.id]),
    );

    final abierta = saved.firstWhere((v) => v.label == 'Abierta');
    final cerrada = saved.firstWhere((v) => v.label == 'Cerrada');

    // Compra general de 185 piezas en Venta.
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.purchase,
        zone: StockZone.sales,
        quantityThousandths: 185000,
        createdAt: DateTime.utc(2026, 12, 30, 9),
      ),
    );

    // Reparte 100 a Abierta y 82 a Cerrada (quedan 3 en General).
    await db.movementsDao.allocateGeneralStockToVariant(
      AllocateGeneralStockToVariantDaoParams(
        servicePointId: pointId,
        productId: productId,
        targetVariantId: abierta.id,
        targetVariantLabel: abierta.label,
        sourceZone: StockZone.sales,
        destinationZone: StockZone.sales,
        quantityThousandths: 100000,
        createdAt: DateTime.utc(2026, 12, 30, 9, 10),
      ),
    );
    await db.movementsDao.allocateGeneralStockToVariant(
      AllocateGeneralStockToVariantDaoParams(
        servicePointId: pointId,
        productId: productId,
        targetVariantId: cerrada.id,
        targetVariantLabel: cerrada.label,
        sourceZone: StockZone.sales,
        destinationZone: StockZone.sales,
        quantityThousandths: 82000,
        createdAt: DateTime.utc(2026, 12, 30, 9, 20),
      ),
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

    final invRes = await invRepo.getPointInventory(pointId);
    final item = (invRes as Success).value.singleWhere(
      (i) => i.product.id == productId,
    );
    expect(item.salesStock, Quantity.fromInt(185));
    expect(item.effectiveBaseSalesStock, Quantity.fromInt(3));
    expect(item.variantStocks[abierta.id]!.salesStock, Quantity.fromInt(100));
    expect(item.variantStocks[cerrada.id]!.salesStock, Quantity.fromInt(82));

    final cutRes = await reportsRepo.getReconciliationReport(
      servicePointId: pointId,
    );
    final cutReport = (cutRes as Success<ReconciliationReport>).value;
    final row = cutReport.rows.singleWhere((r) => r.product.id == productId);
    expect(row.actualSales, Quantity.fromInt(185));
    expect(row.actualWarehouse, Quantity.zero);
    expect(row.actualFinal, Quantity.fromInt(185));
    expect(row.isBalanced, isTrue);
  });

  test('AllocateGeneralStockToVariantUseCase reparte cajas de Bodega General a Venta de variante', () async {
    final saved = await db.variantsDao.saveProductVariants(
      SaveProductVariantsDaoParams(
        productId: productId,
        trackStockByVariant: true,
        variants: const [
          ProductVariantDaoItem(sku: 'LEN-DEP-001', label: 'Deportivo'),
        ],
      ),
    );
    final deportivo = saved.single;

    // Ingresa 3 cajas de 12 pza (36 pzas) en Bodega General.
    await db.movementsDao.recordMovement(
      RecordMovementDaoParams(
        servicePointId: pointId,
        productId: productId,
        type: MovementType.purchase,
        zone: StockZone.warehouse,
        quantityThousandths: 36000,
        createdAt: DateTime.utc(2026, 12, 30, 8),
      ),
    );

    final invRepo = InventoryRepositoryImpl(
      movementsDao: db.movementsDao,
      servicePointsDao: db.servicePointsDao,
      catalogsDao: db.catalogsDao,
    );
    final useCase = AllocateGeneralStockToVariantUseCase(invRepo);

    // Reparte 2 cajas (24 pzas) desde Bodega General directo a Venta de Deportivo.
    final res = await useCase(
      AllocateGeneralStockRequest(
        servicePointId: pointId,
        product: Product(
          id: productId,
          categoryId: '1',
          sku: 'GOR-PLA-001',
          name: 'Gorra Plana',
          baseUnit: 'pza',
          trackStockByVariant: true,
        ),
        targetVariant: ProductVariant(
          id: deportivo.id,
          productId: productId,
          sku: deportivo.sku,
          label: deportivo.label,
        ),
        sourceZone: StockZone.warehouse,
        destinationZone: StockZone.sales,
        quantity: Quantity.fromInt(2),
        selectedPackage: ProductPackage(
          id: '1',
          productId: productId,
          packageId: '1',
          name: 'Caja',
          quantityPerPackage: Quantity.fromInt(12),
        ),
        createdAt: DateTime.utc(2026, 12, 30, 9),
      ),
    );
    expect(res, isA<Success<void>>());

    final inv = (await invRepo.getPointInventory(pointId) as Success).value;
    final item = inv.singleWhere((i) => i.product.id == productId);
    expect(item.effectiveBaseWarehouseStock, Quantity.fromInt(12));
    expect(item.variantStocks[deportivo.id]!.salesStock, Quantity.fromInt(24));
    expect(item.warehouseStock, Quantity.fromInt(12));
    expect(item.salesStock, Quantity.fromInt(24));
    expect(item.totalStock, Quantity.fromInt(36));
  });
}

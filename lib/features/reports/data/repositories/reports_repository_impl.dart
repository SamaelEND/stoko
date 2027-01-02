import 'package:drift/native.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/database/converters/money_mapper.dart';
import '../../../../core/database/converters/quantity_mapper.dart';
import '../../../../core/database/daos/catalogs_dao.dart';
import '../../../../core/database/daos/movements_dao.dart';
import '../../../../core/database/daos/reports_dao.dart';
import '../../../../core/database/daos/service_points_dao.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../../core/value_objects/money.dart';
import '../../../../core/value_objects/quantity.dart';
import '../../../inventory/data/models/catalog_mappers.dart';
import '../../../people/domain/entities/person.dart';
import '../../../inventory/domain/entities/product.dart';
import '../../../inventory/data/models/inventory_mappers.dart';
import '../../../inventory/domain/entities/movement_type.dart';
import '../../domain/entities/movement_log_entry.dart';
import '../../domain/entities/person_consumption_summary.dart';
import '../../domain/entities/reconciliation_row.dart';
import '../../domain/entities/reconciliation_snapshot.dart';
import '../../domain/repositories/reports_repository.dart';

/// Implementación local de [ReportsRepository] usando agregaciones exactas SQL en [ReportsDao].
class ReportsRepositoryImpl implements ReportsRepository {
  const ReportsRepositoryImpl({
    required this._reportsDao,
    required this._movementsDao,
    required this._servicePointsDao,
    required this._catalogsDao,
  });

  final ReportsDao _reportsDao;
  final MovementsDao _movementsDao;
  final ServicePointsDao _servicePointsDao;
  final CatalogsDao _catalogsDao;

  @override
  Future<Result<List<MovementLogEntry>>> getMovementLog(
    MovementLogFilterParams filter,
  ) async {
    try {
      final (rows, products, categories, people) = await (
        _movementsDao.getMovements(
          MovementFilterDaoParams(
            servicePointId: filter.servicePointId,
            productId: filter.productId,
            personId: filter.personId,
            sessionId: filter.sessionId,
            onlyWithoutSession: filter.onlyWithoutSession,
            type: filter.type,
            fromDate: filter.fromDate,
            toDate: filter.toDate,
          ),
        ),
        _catalogsDao.getProducts(),
        _catalogsDao.getCategories(),
        _catalogsDao.getPeople(),
      ).wait;

      final productsById = <String, Product>{
        for (final p in products) p.id: CatalogMappers.productFromData(p),
      };
      final categoryNames = <String, String>{
        for (final c in categories) c.id: c.name,
      };
      final peopleById = <String, Person>{
        for (final pe in people) pe.id: CatalogMappers.personFromData(pe),
      };

      final entries = <MovementLogEntry>[];
      for (final row in rows) {
        final product = productsById[row.productId];
        if (product == null) continue;
        if (filter.categoryId != null &&
            product.categoryId != filter.categoryId) {
          continue;
        }
        entries.add(
          MovementLogEntry(
            movement: InventoryMappers.movementFromData(row),
            product: product,
            categoryName: categoryNames[product.categoryId] ?? 'Sin categoría',
            person: row.personId == null ? null : peopleById[row.personId!],
          ),
        );
      }

      return Success(entries);
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<PersonConsumptionSummary>>> getConsumptionByPerson({
    required String servicePointId,
    String? personId,
    String? sessionId,
    Set<String>? sessionIds,
    Set<String>? shiftIds,
    bool onlyWithoutSession = false,
  }) async {
    try {
      final (rows, products, people) = await (
        _reportsDao.getConsumptionByPerson(
          servicePointId: servicePointId,
          personId: personId,
          sessionId: sessionId,
          sessionIds: sessionIds,
          shiftIds: shiftIds,
          onlyWithoutSession: onlyWithoutSession,
        ),
        _catalogsDao.getProducts(),
        _catalogsDao.getPeople(),
      ).wait;

      final productsById = <String, Product>{
        for (final p in products) p.id: CatalogMappers.productFromData(p),
      };
      final peopleById = <String, Person>{
        for (final pe in people) pe.id: CatalogMappers.personFromData(pe),
      };

      final grouped = <String, List<PersonConsumptionItem>>{};
      for (final row in rows) {
        final product = productsById[row.productId];
        if (product == null || !peopleById.containsKey(row.personId)) continue;
        grouped
            .putIfAbsent(row.personId, () => [])
            .add(
              PersonConsumptionItem(
                product: product,
                quantity: QuantityMapper.fromThousandths(
                  row.totalQuantityThousandths,
                ),
              ),
            );
      }

      final summaries = grouped.entries
          .map(
            (entry) => PersonConsumptionSummary(
              person: peopleById[entry.key]!,
              items: entry.value,
            ),
          )
          .toList(growable: false);

      return Success(summaries);
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<ReconciliationReport>> getReconciliationReport({
    required String servicePointId,
    String? categoryId,
  }) async {
    try {
      final point = await _servicePointsDao.getServicePointById(servicePointId);
      if (point == null) {
        return const FailureResult(
          NotFoundFailure('No se encontró el punto de servicio.'),
        );
      }

      final (aggregates, stocks, products, categories) = await (
        _reportsDao.getMovementTotalsByProduct(
          MovementSummaryFilterDaoParams(
            servicePointId: servicePointId,
            categoryId: categoryId,
          ),
        ),
        _servicePointsDao.getStocksByServicePoint(servicePointId),
        _catalogsDao.getProducts(categoryId: categoryId),
        _catalogsDao.getCategories(),
      ).wait;

      final categoryNames = <String, String>{
        for (final c in categories) c.id: c.name,
      };
      // Suma todas las filas de `point_stocks` por producto (general + variantes)
      // para que el Corte siempre cuadre con el total de Existencias.
      final stockTotalsByProduct = <String, ({int warehouse, int sales})>{};
      for (final s in stocks) {
        final prev = stockTotalsByProduct[s.productId];
        stockTotalsByProduct[s.productId] = (
          warehouse: (prev?.warehouse ?? 0) + s.warehouseStockThousandths,
          sales: (prev?.sales ?? 0) + s.salesStockThousandths,
        );
      }

      final aggregatesByProduct = <String, List<MovementAggregateRow>>{};
      for (final agg in aggregates) {
        aggregatesByProduct.putIfAbsent(agg.productId, () => []).add(agg);
      }

      final rows = <ReconciliationRow>[];
      for (final productData in products) {
        final productAggs = aggregatesByProduct[productData.id] ?? const [];
        final stockTotals = stockTotalsByProduct[productData.id];
        final hasStock =
            stockTotals != null &&
            (stockTotals.warehouse != 0 || stockTotals.sales != 0);
        if (productAggs.isEmpty && !hasStock) continue;

        var initial = 0;
        var purchases = 0;
        var adjustments = 0;
        var sales = 0;
        var internalUse = 0;
        var waste = 0;
        var purchaseCostCents = 0;

        for (final agg in productAggs) {
          switch (agg.type) {
            case MovementType.initialInventory:
              initial += agg.totalQuantityThousandths;
            case MovementType.purchase:
              purchases += agg.totalQuantityThousandths;
              purchaseCostCents += agg.totalCostCents;
            case MovementType.adjustment:
              adjustments += agg.isPositive
                  ? agg.totalQuantityThousandths
                  : -agg.totalQuantityThousandths;
            case MovementType.sale:
              sales += agg.totalQuantityThousandths;
            case MovementType.customerReturn:
              // Las devoluciones de cliente reducen las ventas netas del punto.
              sales -= agg.totalQuantityThousandths;
            case MovementType.internalUse:
              internalUse += agg.totalQuantityThousandths;
            case MovementType.waste:
              waste += agg.totalQuantityThousandths;
            case MovementType.transferToSales:
            case MovementType.returnToWarehouse:
              // Traspasos entre Bodega y Venta no alteran el total neto del punto.
              break;
          }
        }

        rows.add(
          ReconciliationRow(
            product: CatalogMappers.productFromData(productData),
            categoryName:
                categoryNames[productData.categoryId] ?? 'Sin categoría',
            initialStock: QuantityMapper.fromThousandths(initial),
            purchases: QuantityMapper.fromThousandths(purchases),
            netAdjustments: QuantityMapper.fromThousandths(adjustments),
            sales: QuantityMapper.fromThousandths(sales),
            internalUse: QuantityMapper.fromThousandths(internalUse),
            waste: QuantityMapper.fromThousandths(waste),
            actualWarehouse: stockTotals == null
                ? Quantity.zero
                : QuantityMapper.fromThousandths(stockTotals.warehouse),
            actualSales: stockTotals == null
                ? Quantity.zero
                : QuantityMapper.fromThousandths(stockTotals.sales),
            purchaseCost: purchaseCostCents == 0
                ? Money.zero
                : MoneyMapper.fromCents(purchaseCostCents),
          ),
        );
      }

      return Success(
        ReconciliationReport(
          servicePointId: point.id,
          servicePointName: point.name,
          rows: rows,
        ),
      );
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<List<ReconciliationSnapshot>>> getReconciliationSnapshots(
    String servicePointId,
  ) async {
    try {
      final rows = await _reportsDao.getReconciliationSnapshots(servicePointId);
      return Success(rows.map(_snapshotFromData).toList(growable: false));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  @override
  Future<Result<ReconciliationSnapshot>> saveReconciliationSnapshot(
    CreateReconciliationSnapshotParams params,
  ) async {
    try {
      final created = await _reportsDao.insertReconciliationSnapshot(
        CreateReconciliationSnapshotDaoParams(
          servicePointId: params.servicePointId,
          categoryId: params.categoryId,
          productId: params.productId,
          countTarget: params.countTarget.dbValue,
          scopeLabel: params.scopeLabel.trim(),
          baseUnit: params.baseUnit.trim(),
          allowDecimals: params.allowDecimals,
          entriesThousandths: QuantityMapper.toThousandths(params.entries),
          salesThousandths: QuantityMapper.toThousandths(params.sales),
          otherOutThousandths: QuantityMapper.toThousandths(params.otherOut),
          expectedWarehouseThousandths: QuantityMapper.toThousandths(
            params.expectedWarehouse,
          ),
          expectedSalesThousandths: QuantityMapper.toThousandths(
            params.expectedSales,
          ),
          manualCountThousandths: QuantityMapper.toThousandths(
            params.manualCount,
          ),
          differenceThousandths: QuantityMapper.toThousandths(
            params.difference,
          ),
          note: params.note?.trim().isEmpty == true
              ? null
              : params.note?.trim(),
          createdAt: params.createdAt,
        ),
      );
      return Success(_snapshotFromData(created));
    } catch (error) {
      return FailureResult(_mapError(error));
    }
  }

  ReconciliationSnapshot _snapshotFromData(ReconciliationSnapshotData data) {
    return ReconciliationSnapshot(
      id: data.id,
      servicePointId: data.servicePointId,
      categoryId: data.categoryId,
      productId: data.productId,
      countTarget: ReconciliationCountTarget.fromDbValue(data.countTarget),
      scopeLabel: data.scopeLabel,
      baseUnit: data.baseUnit,
      allowDecimals: data.allowDecimals,
      entries: QuantityMapper.fromThousandths(data.entriesThousandths),
      sales: QuantityMapper.fromThousandths(data.salesThousandths),
      otherOut: QuantityMapper.fromThousandths(data.otherOutThousandths),
      expectedWarehouse: QuantityMapper.fromThousandths(
        data.expectedWarehouseThousandths,
      ),
      expectedSales: QuantityMapper.fromThousandths(
        data.expectedSalesThousandths,
      ),
      manualCount: QuantityMapper.fromThousandths(data.manualCountThousandths),
      difference: QuantityMapper.fromThousandths(data.differenceThousandths),
      note: data.note,
      createdAt: data.createdAt,
    );
  }

  Failure _mapError(Object error) {
    if (error is ArgumentError) {
      return ValidationFailure(error.message?.toString() ?? 'Datos inválidos.');
    }
    if (error is SqliteException) {
      return DatabaseFailure('Error de base de datos: ${error.message}');
    }
    return UnexpectedFailure('Ocurrió un error inesperado: $error');
  }
}

import 'package:drift/drift.dart';

import '../../../features/inventory/domain/entities/movement_type.dart';
import '../../../features/inventory/domain/entities/stock_zone.dart';
import '../../../features/service_points/domain/entities/service_point_status.dart';
import '../app_database.dart';
import '../tables/movements_table.dart';
import '../tables/point_stocks_table.dart';
import '../tables/service_points_table.dart';
import '../tables/work_sessions_table.dart';
import '../tables/work_shifts_table.dart';
import 'movements_dao_params.dart';

export 'movements_dao_params.dart';

part 'movements_dao.g.dart';
part 'movements_dao_consolidation.dart';

/// DAO transaccional para registrar y consultar movimientos de stock.
@DriftAccessor(
  tables: [Movements, PointStocks, ServicePoints, WorkSessions, WorkShifts],
)
class MovementsDao extends DatabaseAccessor<AppDatabase>
    with _$MovementsDaoMixin {
  MovementsDao(super.db);

  /// Registra un movimiento y actualiza el saldo de bodega/venta atómicamente.
  Future<MovementData> recordMovement(RecordMovementDaoParams params) {
    if (params.quantityThousandths <= 0) {
      throw ArgumentError('La cantidad del movimiento debe ser mayor a cero.');
    }

    return transaction(() async {
      final point = await (select(
        servicePoints,
      )..where((t) => t.id.equals(params.servicePointId))).getSingleOrNull();
      if (point == null) throw StateError('El punto de servicio no existe.');
      if (point.status != ServicePointStatus.active.dbValue) {
        throw StateError(
          'No se puede registrar un movimiento en un punto cerrado.',
        );
      }

      final stock = await _getOrCreatePointStock(
        servicePointId: params.servicePointId,
        productId: params.productId,
        variantId: params.stockVariantId,
      );

      final isReturnToWaste =
          params.type == MovementType.customerReturn && params.sendToWaste;

      if (!isReturnToWaste) {
        final deltas = _computeDeltas(
          type: params.type,
          zone: params.zone,
          quantityThousandths: params.quantityThousandths,
          isPositive: params.isPositive,
        );

        final nextWarehouse =
            stock.warehouseStockThousandths + deltas.warehouseDelta;
        final nextSales = stock.salesStockThousandths + deltas.salesDelta;
        if (nextWarehouse < 0) {
          throw StateError(
            'Stock insuficiente en Bodega para este movimiento.',
          );
        }
        if (nextSales < 0) {
          throw StateError('Stock insuficiente en Venta para este movimiento.');
        }

        await (update(
          pointStocks,
        )..where((table) => table.id.equals(stock.id))).write(
          PointStocksCompanion(
            warehouseStockThousandths: Value(nextWarehouse),
            salesStockThousandths: Value(nextSales),
          ),
        );
      }

      // Asocia automáticamente el movimiento a la sesión y turno abiertos del punto.
      final (:openSession, :openShift) = await _findOpenSessionAndShift(
        params.servicePointId,
      );

      final created = await into(movements).insertReturning(
        MovementsCompanion.insert(
          servicePointId: params.servicePointId,
          productId: params.productId,
          variantId: Value(params.variantId),
          variantLabel: Value(params.variantLabel),
          personId: Value(params.personId),
          sessionId: Value(openSession?.id),
          shiftId: Value(openShift?.id),
          type: params.type.dbValue,
          zone: params.zone.dbValue,
          quantityThousandths: params.quantityThousandths,
          isPositive: Value(params.isPositive),
          totalCostCents: Value(params.totalCostCents),
          note: Value(params.note),
          createdAt: params.createdAt.toUtc(),
        ),
      );

      // Si una devolución de cliente va a merma, registra ambos movimientos en
      // la misma transacción: trazabilidad completa con impacto neto 0 en stock.
      if (isReturnToWaste) {
        final trimmedNote = params.note?.trim();
        final wasteNote = (trimmedNote != null && trimmedNote.isNotEmpty)
            ? 'Merma por devolución · $trimmedNote'
            : 'Merma por devolución';
        await into(movements).insert(
          MovementsCompanion.insert(
            servicePointId: params.servicePointId,
            productId: params.productId,
            variantId: Value(params.variantId),
            variantLabel: Value(params.variantLabel),
            personId: Value(params.personId),
            sessionId: Value(openSession?.id),
            shiftId: Value(openShift?.id),
            type: MovementType.waste.dbValue,
            zone: params.zone.dbValue,
            quantityThousandths: params.quantityThousandths,
            isPositive: const Value(true),
            note: Value(wasteNote),
            createdAt: params.createdAt.toUtc(),
          ),
        );
      }

      return created;
    });
  }

  /// Registra una venta completa en una sola transacción: inserta un movimiento
  /// de tipo `SALE` por línea y descuenta stock de Venta o revierte todo si falla.
  Future<List<MovementData>> recordSale(RecordSaleDaoParams params) {
    if (params.lines.isEmpty) {
      throw ArgumentError('La venta debe incluir al menos un producto.');
    }
    for (final line in params.lines) {
      if (line.quantityThousandths <= 0) {
        throw ArgumentError('La cantidad de cada línea debe ser mayor a cero.');
      }
      if (line.totalCostCents < 0) {
        throw ArgumentError('El total de cada línea no puede ser negativo.');
      }
    }

    return transaction(() async {
      final point = await (select(
        servicePoints,
      )..where((t) => t.id.equals(params.servicePointId))).getSingleOrNull();
      if (point == null) throw StateError('El punto de servicio no existe.');
      if (point.status != ServicePointStatus.active.dbValue) {
        throw StateError(
          'No se puede registrar un movimiento en un punto cerrado.',
        );
      }

      final (:openSession, :openShift) = await _findOpenSessionAndShift(
        params.servicePointId,
      );

      final created = <MovementData>[];
      for (final line in params.lines) {
        final stock = await _getOrCreatePointStock(
          servicePointId: params.servicePointId,
          productId: line.productId,
          variantId: line.stockVariantId,
        );

        var currentWarehouse = stock.warehouseStockThousandths;
        var currentSales = stock.salesStockThousandths;

        // Si el stock en Venta no alcanza pero sí hay en Bodega, registra un
        // traspaso automático atómico antes de descontar la venta.
        if (currentSales < line.quantityThousandths) {
          final shortfall = line.quantityThousandths - currentSales;
          if (currentWarehouse < shortfall) {
            throw StateError(
              'Stock insuficiente en Venta y Bodega para este movimiento.',
            );
          }
          currentWarehouse -= shortfall;
          currentSales += shortfall;
          await into(movements).insert(
            MovementsCompanion.insert(
              servicePointId: params.servicePointId,
              productId: line.productId,
              variantId: Value(line.variantId),
              variantLabel: Value(line.variantLabel),
              sessionId: Value(openSession?.id),
              shiftId: Value(openShift?.id),
              type: MovementType.transferToSales.dbValue,
              zone: StockZone.sales.dbValue,
              quantityThousandths: shortfall,
              isPositive: const Value(true),
              note: const Value('Traspaso automático por venta'),
              createdAt: params.createdAt.toUtc(),
            ),
          );
        }

        final nextSales = currentSales - line.quantityThousandths;
        await (update(
          pointStocks,
        )..where((table) => table.id.equals(stock.id))).write(
          PointStocksCompanion(
            warehouseStockThousandths: Value(currentWarehouse),
            salesStockThousandths: Value(nextSales),
          ),
        );

        final row = await into(movements).insertReturning(
          MovementsCompanion.insert(
            servicePointId: params.servicePointId,
            productId: line.productId,
            variantId: Value(line.variantId),
            variantLabel: Value(line.variantLabel),
            personId: Value(params.personId),
            sessionId: Value(openSession?.id),
            shiftId: Value(openShift?.id),
            type: MovementType.sale.dbValue,
            zone: StockZone.sales.dbValue,
            quantityThousandths: line.quantityThousandths,
            isPositive: const Value(true),
            totalCostCents: Value(line.totalCostCents),
            note: Value(params.note),
            createdAt: params.createdAt.toUtc(),
          ),
        );
        created.add(row);
      }
      return created;
    });
  }

  /// Traspasa existencias del saldo general (`variantId == null`) a una variante
  /// específica en la misma zona dentro de una transacción atómica, registrando
  /// ajustes compensados (`-` general y `+` variante) para que el Corte siga cuadrando.
  Future<void> allocateGeneralStockToVariant(
    AllocateGeneralStockToVariantDaoParams params,
  ) {
    if (params.quantityThousandths <= 0) {
      throw ArgumentError('La cantidad a traspasar debe ser mayor a cero.');
    }

    return transaction(() async {
      final point = await (select(
        servicePoints,
      )..where((t) => t.id.equals(params.servicePointId))).getSingleOrNull();
      if (point == null) throw StateError('El punto de servicio no existe.');
      if (point.status != ServicePointStatus.active.dbValue) {
        throw StateError(
          'No se puede registrar un movimiento en un punto cerrado.',
        );
      }

      final baseStock = await _getOrCreatePointStock(
        servicePointId: params.servicePointId,
        productId: params.productId,
      );
      final sourceIsWarehouse = params.sourceZone == StockZone.warehouse;
      final available = sourceIsWarehouse
          ? baseStock.warehouseStockThousandths
          : baseStock.salesStockThousandths;
      if (available < params.quantityThousandths) {
        final zoneLabel = sourceIsWarehouse ? 'Bodega' : 'Venta';
        throw StateError(
          'Stock general insuficiente en $zoneLabel para traspasar a la variante.',
        );
      }

      final variantStock = await _getOrCreatePointStock(
        servicePointId: params.servicePointId,
        productId: params.productId,
        variantId: params.targetVariantId,
      );

      await (update(
        pointStocks,
      )..where((table) => table.id.equals(baseStock.id))).write(
        sourceIsWarehouse
            ? PointStocksCompanion(
                warehouseStockThousandths: Value(
                  baseStock.warehouseStockThousandths -
                      params.quantityThousandths,
                ),
              )
            : PointStocksCompanion(
                salesStockThousandths: Value(
                  baseStock.salesStockThousandths - params.quantityThousandths,
                ),
              ),
      );

      final destIsWarehouse = params.destinationZone == StockZone.warehouse;
      await (update(
        pointStocks,
      )..where((table) => table.id.equals(variantStock.id))).write(
        destIsWarehouse
            ? PointStocksCompanion(
                warehouseStockThousandths: Value(
                  variantStock.warehouseStockThousandths +
                      params.quantityThousandths,
                ),
              )
            : PointStocksCompanion(
                salesStockThousandths: Value(
                  variantStock.salesStockThousandths +
                      params.quantityThousandths,
                ),
              ),
      );

      final (:openSession, :openShift) = await _findOpenSessionAndShift(
        params.servicePointId,
      );

      final extraNote = params.note?.trim();
      final suffix = (extraNote != null && extraNote.isNotEmpty)
          ? ' · $extraNote'
          : '';
      final utcNow = params.createdAt.toUtc();

      await into(movements).insert(
        MovementsCompanion.insert(
          servicePointId: params.servicePointId,
          productId: params.productId,
          sessionId: Value(openSession?.id),
          shiftId: Value(openShift?.id),
          type: MovementType.adjustment.dbValue,
          zone: params.sourceZone.dbValue,
          quantityThousandths: params.quantityThousandths,
          isPositive: const Value(false),
          note: Value('Reparto a variante ${params.targetVariantLabel}$suffix'),
          createdAt: utcNow,
        ),
      );
      await into(movements).insert(
        MovementsCompanion.insert(
          servicePointId: params.servicePointId,
          productId: params.productId,
          variantId: Value(params.targetVariantId),
          variantLabel: Value(params.targetVariantLabel),
          sessionId: Value(openSession?.id),
          shiftId: Value(openShift?.id),
          type: MovementType.adjustment.dbValue,
          zone: params.destinationZone.dbValue,
          quantityThousandths: params.quantityThousandths,
          isPositive: const Value(true),
          note: Value('Recibido desde stock general$suffix'),
          createdAt: utcNow,
        ),
      );
    });
  }

  Future<MovementData?> getMovementById(int id) {
    return (select(
      movements,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
  }

  Future<List<MovementData>> getMovements(MovementFilterDaoParams filter) {
    final query = select(movements)
      ..where((table) => table.servicePointId.equals(filter.servicePointId))
      ..orderBy([
        (table) => OrderingTerm.desc(table.createdAt),
        (table) => OrderingTerm.desc(table.id),
      ]);

    if (filter.productId != null) {
      query.where((table) => table.productId.equals(filter.productId!));
    }
    if (filter.personId != null) {
      query.where((table) => table.personId.equals(filter.personId!));
    }
    if (filter.onlyWithoutSession) {
      query.where((table) => table.sessionId.isNull());
    } else if (filter.sessionId != null) {
      query.where((table) => table.sessionId.equals(filter.sessionId!));
    }
    if (filter.shiftId != null) {
      query.where((table) => table.shiftId.equals(filter.shiftId!));
    }
    if (filter.type != null) {
      query.where((table) => table.type.equals(filter.type!.dbValue));
    }
    if (filter.fromDate != null) {
      query.where(
        (table) => table.createdAt.isBiggerOrEqualValue(filter.fromDate!),
      );
    }
    if (filter.toDate != null) {
      query.where(
        (table) => table.createdAt.isSmallerOrEqualValue(filter.toDate!),
      );
    }
    if (filter.limit != null && filter.limit! > 0) {
      query.limit(filter.limit!);
    }

    return query.get();
  }

  Future<({WorkSessionData? openSession, WorkShiftData? openShift})>
  _findOpenSessionAndShift(int servicePointId) async {
    final openSession =
        await (select(workSessions)
              ..where(
                (table) =>
                    table.servicePointId.equals(servicePointId) &
                    table.closedAt.isNull(),
              )
              ..orderBy([(table) => OrderingTerm.desc(table.id)])
              ..limit(1))
            .getSingleOrNull();
    final openShift = openSession == null
        ? null
        : await (select(workShifts)
                ..where(
                  (table) =>
                      table.sessionId.equals(openSession.id) &
                      table.closedAt.isNull(),
                )
                ..orderBy([(table) => OrderingTerm.desc(table.id)])
                ..limit(1))
              .getSingleOrNull();
    return (openSession: openSession, openShift: openShift);
  }

  Future<PointStockData> _getOrCreatePointStock({
    required int servicePointId,
    required int productId,
    int? variantId,
  }) async {
    final existing =
        await (select(pointStocks)..where(
              (table) =>
                  table.servicePointId.equals(servicePointId) &
                  table.productId.equals(productId) &
                  (variantId == null
                      ? table.variantId.isNull()
                      : table.variantId.equals(variantId)),
            ))
            .getSingleOrNull();
    if (existing != null) {
      return existing;
    }
    return into(pointStocks).insertReturning(
      PointStocksCompanion.insert(
        servicePointId: servicePointId,
        productId: productId,
        variantId: Value(variantId),
      ),
    );
  }

  /// Única fuente de verdad para el impacto por tipo y zona de movimiento.
  ({int warehouseDelta, int salesDelta}) _computeDeltas({
    required MovementType type,
    required StockZone zone,
    required int quantityThousandths,
    required bool isPositive,
  }) {
    final signedAdjustment = isPositive
        ? quantityThousandths
        : -quantityThousandths;
    return switch (type) {
      MovementType.initialInventory ||
      MovementType.purchase ||
      MovementType.customerReturn =>
        zone == StockZone.warehouse
            ? (warehouseDelta: quantityThousandths, salesDelta: 0)
            : (warehouseDelta: 0, salesDelta: quantityThousandths),
      MovementType.transferToSales => (
        warehouseDelta: -quantityThousandths,
        salesDelta: quantityThousandths,
      ),
      MovementType.returnToWarehouse => (
        warehouseDelta: quantityThousandths,
        salesDelta: -quantityThousandths,
      ),
      MovementType.sale || MovementType.internalUse || MovementType.waste =>
        zone == StockZone.warehouse
            ? (warehouseDelta: -quantityThousandths, salesDelta: 0)
            : (warehouseDelta: 0, salesDelta: -quantityThousandths),
      MovementType.adjustment =>
        zone == StockZone.warehouse
            ? (warehouseDelta: signedAdjustment, salesDelta: 0)
            : (warehouseDelta: 0, salesDelta: signedAdjustment),
    };
  }
}

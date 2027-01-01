import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';

import '../../../features/inventory/domain/entities/movement_type.dart';
import '../../../features/inventory/domain/entities/stock_zone.dart';
import '../../../features/service_points/domain/entities/service_point_status.dart';
import '../app_database.dart';
import '../tables/movements_table.dart';
import '../tables/point_stocks_table.dart';
import '../tables/service_points_table.dart';
import '../tables/work_sessions_table.dart';
import '../tables/work_shifts_table.dart';

part 'movements_dao.g.dart';

final class RecordMovementDaoParams extends Equatable {
  const RecordMovementDaoParams({
    required this.servicePointId,
    required this.productId,
    this.personId,
    required this.type,
    required this.zone,
    required this.quantityThousandths,
    this.isPositive = true,
    this.sendToWaste = false,
    this.totalCostCents,
    this.note,
    required this.createdAt,
  });

  final int servicePointId;
  final int productId;
  final int? personId;
  final MovementType type;
  final StockZone zone;
  final int quantityThousandths;
  final bool isPositive;
  final bool sendToWaste;
  final int? totalCostCents;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    servicePointId,
    productId,
    personId,
    type,
    zone,
    quantityThousandths,
    isPositive,
    sendToWaste,
    totalCostCents,
    note,
    createdAt,
  ];
}

final class RecordSaleLineDaoParams extends Equatable {
  const RecordSaleLineDaoParams({
    required this.productId,
    required this.quantityThousandths,
    required this.totalCostCents,
  });

  final int productId;
  final int quantityThousandths;
  final int totalCostCents;

  @override
  List<Object?> get props => [productId, quantityThousandths, totalCostCents];
}

final class RecordSaleDaoParams extends Equatable {
  const RecordSaleDaoParams({
    required this.servicePointId,
    this.personId,
    required this.lines,
    this.note,
    required this.createdAt,
  });

  final int servicePointId;
  final int? personId;
  final List<RecordSaleLineDaoParams> lines;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [servicePointId, personId, lines, note, createdAt];
}

final class MovementFilterDaoParams extends Equatable {
  const MovementFilterDaoParams({
    required this.servicePointId,
    this.productId,
    this.personId,
    this.sessionId,
    this.shiftId,
    this.onlyWithoutSession = false,
    this.type,
    this.fromDate,
    this.toDate,
    this.limit,
  });

  final int servicePointId;
  final int? productId;
  final int? personId;
  final int? sessionId;
  final int? shiftId;
  final bool onlyWithoutSession;
  final MovementType? type;
  final DateTime? fromDate;
  final DateTime? toDate;
  final int? limit;

  @override
  List<Object?> get props => [
    servicePointId,
    productId,
    personId,
    sessionId,
    shiftId,
    onlyWithoutSession,
    type,
    fromDate,
    toDate,
    limit,
  ];
}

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
      final point =
          await (select(servicePoints)
                ..where((table) => table.id.equals(params.servicePointId)))
              .getSingleOrNull();
      if (point == null) {
        throw StateError('El punto de servicio no existe.');
      }
      if (point.status != ServicePointStatus.active.dbValue) {
        throw StateError(
          'No se puede registrar un movimiento en un punto cerrado.',
        );
      }

      final stock = await _getOrCreatePointStock(
        servicePointId: params.servicePointId,
        productId: params.productId,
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
      final openSession =
          await (select(workSessions)
                ..where(
                  (table) =>
                      table.servicePointId.equals(params.servicePointId) &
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

      final created = await into(movements).insertReturning(
        MovementsCompanion.insert(
          servicePointId: params.servicePointId,
          productId: params.productId,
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
      final point =
          await (select(servicePoints)
                ..where((table) => table.id.equals(params.servicePointId)))
              .getSingleOrNull();
      if (point == null) {
        throw StateError('El punto de servicio no existe.');
      }
      if (point.status != ServicePointStatus.active.dbValue) {
        throw StateError(
          'No se puede registrar un movimiento en un punto cerrado.',
        );
      }

      final openSession =
          await (select(workSessions)
                ..where(
                  (table) =>
                      table.servicePointId.equals(params.servicePointId) &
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

      final created = <MovementData>[];
      for (final line in params.lines) {
        final stock = await _getOrCreatePointStock(
          servicePointId: params.servicePointId,
          productId: line.productId,
        );
        final deltas = _computeDeltas(
          type: MovementType.sale,
          zone: StockZone.sales,
          quantityThousandths: line.quantityThousandths,
          isPositive: true,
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

        final row = await into(movements).insertReturning(
          MovementsCompanion.insert(
            servicePointId: params.servicePointId,
            productId: line.productId,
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

  Future<PointStockData> _getOrCreatePointStock({
    required int servicePointId,
    required int productId,
  }) async {
    final existing =
        await (select(pointStocks)..where(
              (table) =>
                  table.servicePointId.equals(servicePointId) &
                  table.productId.equals(productId),
            ))
            .getSingleOrNull();
    if (existing != null) {
      return existing;
    }
    return into(pointStocks).insertReturning(
      PointStocksCompanion.insert(
        servicePointId: servicePointId,
        productId: productId,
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

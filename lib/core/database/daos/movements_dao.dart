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

final class MovementFilterDaoParams extends Equatable {
  const MovementFilterDaoParams({
    required this.servicePointId,
    this.productId,
    this.personId,
    this.sessionId,
    this.onlyWithoutSession = false,
    this.type,
    this.includeVoided = true,
    this.fromDate,
    this.toDate,
  });

  final int servicePointId;
  final int? productId;
  final int? personId;
  final int? sessionId;
  final bool onlyWithoutSession;
  final MovementType? type;
  final bool includeVoided;
  final DateTime? fromDate;
  final DateTime? toDate;

  @override
  List<Object?> get props => [
    servicePointId,
    productId,
    personId,
    sessionId,
    onlyWithoutSession,
    type,
    includeVoided,
    fromDate,
    toDate,
  ];
}

/// DAO transaccional para registrar, consultar y anular movimientos de stock.
@DriftAccessor(tables: [Movements, PointStocks, ServicePoints, WorkSessions])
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

        await (update(
          pointStocks,
        )..where((table) => table.id.equals(stock.id))).write(
          PointStocksCompanion(
            warehouseStockThousandths: Value(
              stock.warehouseStockThousandths + deltas.warehouseDelta,
            ),
            salesStockThousandths: Value(
              stock.salesStockThousandths + deltas.salesDelta,
            ),
          ),
        );
      }

      // Asocia automáticamente el movimiento a la sesión abierta del punto, si existe.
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

      final created = await into(movements).insertReturning(
        MovementsCompanion.insert(
          servicePointId: params.servicePointId,
          productId: params.productId,
          personId: Value(params.personId),
          sessionId: Value(openSession?.id),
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

  /// Anula total o parcialmente un movimiento, revierte su impacto en el saldo
  /// y guarda el motivo en `note`.
  ///
  /// En anulación parcial (`0 < quantityThousandths < movement.quantityThousandths`):
  /// - Reduce el movimiento original a la cantidad vigente restante (ajustando costo proporcional).
  /// - Inserta un nuevo registro en `movements` con `isVoided: true` por la cantidad anulada
  ///   para preservar trazabilidad en Bitácora y exactitud en el Cuadrante de Cuadre.
  Future<MovementData> voidMovement(
    int movementId, {
    String? reason,
    int? quantityThousandths,
    bool sendToWaste = false,
    DateTime? voidedAt,
  }) {
    if (quantityThousandths != null && quantityThousandths <= 0) {
      throw ArgumentError('La cantidad a anular debe ser mayor a cero.');
    }

    return transaction(() async {
      final movement = await (select(
        movements,
      )..where((table) => table.id.equals(movementId))).getSingleOrNull();
      if (movement == null) {
        throw StateError('El movimiento no existe.');
      }
      if (movement.isVoided) {
        throw StateError('El movimiento ya fue anulado.');
      }

      final point =
          await (select(servicePoints)
                ..where((table) => table.id.equals(movement.servicePointId)))
              .getSingleOrNull();
      if (point == null || point.status != ServicePointStatus.active.dbValue) {
        throw StateError(
          'No se puede anular un movimiento de un punto cerrado.',
        );
      }

      final voidQty = quantityThousandths ?? movement.quantityThousandths;
      if (voidQty > movement.quantityThousandths) {
        throw ArgumentError(
          'No puedes anular una cantidad mayor a la registrada en el movimiento.',
        );
      }

      final stock = await _getOrCreatePointStock(
        servicePointId: movement.servicePointId,
        productId: movement.productId,
      );

      final movementZone = StockZone.fromDbValue(movement.zone);
      final deltas = _computeDeltas(
        type: MovementType.fromDbValue(movement.type),
        zone: movementZone,
        quantityThousandths: voidQty,
        isPositive: movement.isPositive,
      );
      final wasteDeltas = sendToWaste
          ? _computeDeltas(
              type: MovementType.waste,
              zone: movementZone,
              quantityThousandths: voidQty,
              isPositive: true,
            )
          : (warehouseDelta: 0, salesDelta: 0);

      await (update(
        pointStocks,
      )..where((table) => table.id.equals(stock.id))).write(
        PointStocksCompanion(
          warehouseStockThousandths: Value(
            stock.warehouseStockThousandths -
                deltas.warehouseDelta +
                wasteDeltas.warehouseDelta,
          ),
          salesStockThousandths: Value(
            stock.salesStockThousandths -
                deltas.salesDelta +
                wasteDeltas.salesDelta,
          ),
        ),
      );

      final trimmedReason = reason?.trim();
      final effectiveVoidedAt = (voidedAt ?? DateTime.now()).toUtc();
      final isPartial = voidQty < movement.quantityThousandths;

      Future<void> insertWasteIfNeeded() async {
        if (!sendToWaste) return;
        final wasteNote = (trimmedReason != null && trimmedReason.isNotEmpty)
            ? 'Merma por anulación · $trimmedReason'
            : 'Merma por anulación';
        await into(movements).insert(
          MovementsCompanion.insert(
            servicePointId: movement.servicePointId,
            productId: movement.productId,
            personId: Value(movement.personId),
            sessionId: Value(movement.sessionId),
            type: MovementType.waste.dbValue,
            zone: movement.zone,
            quantityThousandths: voidQty,
            isPositive: const Value(true),
            note: Value(wasteNote),
            createdAt: effectiveVoidedAt,
          ),
        );
      }

      if (isPartial) {
        final remainingQty = movement.quantityThousandths - voidQty;
        final originalCost = movement.totalCostCents;
        final int? remainingCost = originalCost == null
            ? null
            : (originalCost * remainingQty) ~/ movement.quantityThousandths;
        final int? voidedCost = originalCost == null
            ? null
            : originalCost - remainingCost!;

        await (update(
          movements,
        )..where((table) => table.id.equals(movementId))).write(
          MovementsCompanion(
            quantityThousandths: Value(remainingQty),
            totalCostCents: Value(remainingCost),
          ),
        );

        final partialNote = (trimmedReason != null && trimmedReason.isNotEmpty)
            ? 'Anulación parcial · Motivo anulación: $trimmedReason'
            : 'Anulación parcial';

        final createdVoid = await into(movements).insertReturning(
          MovementsCompanion.insert(
            servicePointId: movement.servicePointId,
            productId: movement.productId,
            personId: Value(movement.personId),
            sessionId: Value(movement.sessionId),
            type: movement.type,
            zone: movement.zone,
            quantityThousandths: voidQty,
            isPositive: Value(movement.isPositive),
            totalCostCents: Value(voidedCost),
            note: Value(partialNote),
            isVoided: const Value(true),
            createdAt: effectiveVoidedAt,
          ),
        );
        await insertWasteIfNeeded();
        return createdVoid;
      }

      final updatedNote = (trimmedReason != null && trimmedReason.isNotEmpty)
          ? (movement.note != null && movement.note!.trim().isNotEmpty
                ? '${movement.note!.trim()} · Motivo anulación: $trimmedReason'
                : 'Motivo anulación: $trimmedReason')
          : movement.note;

      await (update(
        movements,
      )..where((table) => table.id.equals(movementId))).write(
        MovementsCompanion(
          isVoided: const Value(true),
          note: Value(updatedNote),
        ),
      );
      await insertWasteIfNeeded();

      return (select(
        movements,
      )..where((table) => table.id.equals(movementId))).getSingle();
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
    if (filter.type != null) {
      query.where((table) => table.type.equals(filter.type!.dbValue));
    }
    if (!filter.includeVoided) {
      query.where((table) => table.isVoided.equals(false));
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

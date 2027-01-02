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

part 'service_points_dao.g.dart';

final class CreateServicePointDaoParams extends Equatable {
  const CreateServicePointDaoParams({
    required this.name,
    required this.startDate,
    this.endDate,
    this.status = ServicePointStatus.active,
    this.timezone = 'America/Merida',
    this.originPointId,
  });

  final String name;
  final DateTime startDate;
  final DateTime? endDate;
  final ServicePointStatus status;
  final String timezone;
  final String? originPointId;

  @override
  List<Object?> get props => [
    name,
    startDate,
    endDate,
    status,
    timezone,
    originPointId,
  ];
}

final class CarryOverStockDaoItem extends Equatable {
  const CarryOverStockDaoItem({
    required this.productId,
    required this.warehouseStockThousandths,
    required this.salesStockThousandths,
  });

  final String productId;
  final int warehouseStockThousandths;
  final int salesStockThousandths;

  @override
  List<Object?> get props => [
    productId,
    warehouseStockThousandths,
    salesStockThousandths,
  ];
}

final class CreateServicePointWithCarryOverDaoParams extends Equatable {
  const CreateServicePointWithCarryOverDaoParams({
    required this.name,
    required this.startDate,
    this.timezone = 'America/Merida',
    this.originPointId,
    this.carryOverItems = const [],
  });

  final String name;
  final DateTime startDate;
  final String timezone;
  final String? originPointId;
  final List<CarryOverStockDaoItem> carryOverItems;

  @override
  List<Object?> get props => [
    name,
    startDate,
    timezone,
    originPointId,
    carryOverItems,
  ];
}

final class UpdateServicePointDaoParams extends Equatable {
  const UpdateServicePointDaoParams({
    required this.id,
    required this.name,
    required this.startDate,
    this.endDate,
  });

  final String id;
  final String name;
  final DateTime startDate;
  final DateTime? endDate;

  @override
  List<Object?> get props => [id, name, startDate, endDate];
}

final class CloseServicePointDaoParams extends Equatable {
  const CloseServicePointDaoParams({required this.id, required this.endDate});

  final String id;
  final DateTime endDate;

  @override
  List<Object?> get props => [id, endDate];
}

/// DAO para gestión de puntos de servicio, saldos y continuidad atómica.
@DriftAccessor(
  tables: [ServicePoints, PointStocks, Movements, WorkSessions, WorkShifts],
)
class ServicePointsDao extends DatabaseAccessor<AppDatabase>
    with _$ServicePointsDaoMixin {
  ServicePointsDao(super.db);

  Future<List<ServicePointData>> getServicePoints({
    ServicePointStatus? status,
  }) {
    final query = select(servicePoints)
      ..orderBy([
        (table) => OrderingTerm.desc(table.startDate),
        (table) => OrderingTerm.desc(table.id),
      ]);
    if (status != null) {
      query.where((table) => table.status.equals(status.dbValue));
    }
    return query.get();
  }

  Future<ServicePointData?> getServicePointById(String id) {
    return (select(
      servicePoints,
    )..where((table) => table.id.equals(id))).getSingleOrNull();
  }

  Future<ServicePointData> insertServicePoint(
    CreateServicePointDaoParams params,
  ) {
    return into(servicePoints).insertReturning(
      ServicePointsCompanion.insert(
        name: params.name,
        startDate: params.startDate.toUtc(),
        endDate: Value(params.endDate?.toUtc()),
        status: params.status.dbValue,
        timezone: Value(params.timezone),
        originPointId: Value(params.originPointId),
      ),
    );
  }

  /// Crea un punto de servicio y arrastra sus saldos iniciales + movimientos en una sola transacción.
  Future<ServicePointData> createServicePointWithCarryOver(
    CreateServicePointWithCarryOverDaoParams params,
  ) {
    return transaction(() async {
      final startUtc = params.startDate.toUtc();
      final createdPoint = await into(servicePoints).insertReturning(
        ServicePointsCompanion.insert(
          name: params.name,
          startDate: startUtc,
          status: ServicePointStatus.active.dbValue,
          timezone: Value(params.timezone),
          originPointId: Value(params.originPointId),
        ),
      );

      for (final item in params.carryOverItems) {
        if (item.warehouseStockThousandths < 0 ||
            item.salesStockThousandths < 0) {
          throw ArgumentError(
            'Los saldos iniciales a arrastrar no pueden ser negativos.',
          );
        }
        if (item.warehouseStockThousandths == 0 &&
            item.salesStockThousandths == 0) {
          continue;
        }

        await into(pointStocks).insert(
          PointStocksCompanion.insert(
            servicePointId: createdPoint.id,
            productId: item.productId,
            warehouseStockThousandths: Value(item.warehouseStockThousandths),
            salesStockThousandths: Value(item.salesStockThousandths),
          ),
        );

        if (item.warehouseStockThousandths > 0) {
          await into(movements).insert(
            MovementsCompanion.insert(
              servicePointId: createdPoint.id,
              productId: item.productId,
              type: MovementType.initialInventory.dbValue,
              zone: StockZone.warehouse.dbValue,
              quantityThousandths: item.warehouseStockThousandths,
              createdAt: startUtc,
            ),
          );
        }

        if (item.salesStockThousandths > 0) {
          await into(movements).insert(
            MovementsCompanion.insert(
              servicePointId: createdPoint.id,
              productId: item.productId,
              type: MovementType.initialInventory.dbValue,
              zone: StockZone.sales.dbValue,
              quantityThousandths: item.salesStockThousandths,
              createdAt: startUtc,
            ),
          );
        }
      }

      return createdPoint;
    });
  }

  Future<bool> updateServicePoint(UpdateServicePointDaoParams params) async {
    final updatedRows =
        await (update(
          servicePoints,
        )..where((table) => table.id.equals(params.id))).write(
          ServicePointsCompanion(
            name: Value(params.name),
            startDate: Value(params.startDate.toUtc()),
            endDate: Value(params.endDate?.toUtc()),
          ),
        );
    return updatedRows > 0;
  }

  Future<bool> closeServicePoint(CloseServicePointDaoParams params) {
    return transaction(() async {
      final endUtc = params.endDate.toUtc();
      final updatedRows =
          await (update(
            servicePoints,
          )..where((table) => table.id.equals(params.id))).write(
            ServicePointsCompanion(
              status: Value(ServicePointStatus.closed.dbValue),
              endDate: Value(endUtc),
            ),
          );
      if (updatedRows > 0) {
        // Cierra automáticamente cualquier sesión y turno abierto del punto al cerrarlo.
        final openSessions =
            await (select(workSessions)..where(
                  (table) =>
                      table.servicePointId.equals(params.id) &
                      table.closedAt.isNull(),
                ))
                .get();
        if (openSessions.isNotEmpty) {
          final openIds = openSessions.map((s) => s.id).toList(growable: false);
          await (update(workShifts)..where(
                (table) =>
                    table.sessionId.isIn(openIds) & table.closedAt.isNull(),
              ))
              .write(WorkShiftsCompanion(closedAt: Value(endUtc)));
          await (update(workSessions)..where((table) => table.id.isIn(openIds)))
              .write(WorkSessionsCompanion(closedAt: Value(endUtc)));
        }
      }
      return updatedRows > 0;
    });
  }

  Future<List<PointStockData>> getStocksByServicePoint(String servicePointId) {
    return (select(pointStocks)
          ..where((table) => table.servicePointId.equals(servicePointId))
          ..orderBy([(table) => OrderingTerm.asc(table.productId)]))
        .get();
  }

  Future<PointStockData?> getProductStock({
    required String servicePointId,
    required String productId,
    String? variantId,
  }) {
    return (select(pointStocks)..where(
          (table) =>
              table.servicePointId.equals(servicePointId) &
              table.productId.equals(productId) &
              (variantId == null
                  ? table.variantId.isNull()
                  : table.variantId.equals(variantId)),
        ))
        .getSingleOrNull();
  }
}

import 'package:drift/drift.dart';
import 'package:equatable/equatable.dart';

import '../../../features/inventory/domain/entities/movement_type.dart';
import '../app_database.dart';
import '../tables/movements_table.dart';
import '../tables/people_table.dart';
import '../tables/products_table.dart';
import '../tables/reconciliation_snapshots_table.dart';

part 'reports_dao.g.dart';

final class MovementSummaryFilterDaoParams extends Equatable {
  const MovementSummaryFilterDaoParams({
    required this.servicePointId,
    this.categoryId,
    this.productId,
    this.personId,
    this.type,
  });

  final String servicePointId;
  final String? categoryId;
  final String? productId;
  final String? personId;
  final MovementType? type;

  @override
  List<Object?> get props => [
    servicePointId,
    categoryId,
    productId,
    personId,
    type,
  ];
}

final class MovementAggregateRow extends Equatable {
  const MovementAggregateRow({
    required this.productId,
    required this.type,
    required this.isPositive,
    required this.totalQuantityThousandths,
    required this.totalCostCents,
  });

  final String productId;
  final MovementType type;
  final bool isPositive;
  final int totalQuantityThousandths;
  final int totalCostCents;

  @override
  List<Object?> get props => [
    productId,
    type,
    isPositive,
    totalQuantityThousandths,
    totalCostCents,
  ];
}

final class PersonConsumptionRow extends Equatable {
  const PersonConsumptionRow({
    required this.personId,
    required this.productId,
    required this.totalQuantityThousandths,
  });

  final String personId;
  final String productId;
  final int totalQuantityThousandths;

  @override
  List<Object?> get props => [personId, productId, totalQuantityThousandths];
}

final class CreateReconciliationSnapshotDaoParams extends Equatable {
  const CreateReconciliationSnapshotDaoParams({
    required this.servicePointId,
    this.categoryId,
    this.productId,
    this.countTarget = 'TOTAL',
    required this.scopeLabel,
    required this.baseUnit,
    required this.allowDecimals,
    required this.entriesThousandths,
    required this.salesThousandths,
    required this.otherOutThousandths,
    required this.expectedWarehouseThousandths,
    required this.expectedSalesThousandths,
    required this.manualCountThousandths,
    required this.differenceThousandths,
    this.note,
    required this.createdAt,
  });

  final String servicePointId;
  final String? categoryId;
  final String? productId;
  final String countTarget;
  final String scopeLabel;
  final String baseUnit;
  final bool allowDecimals;
  final int entriesThousandths;
  final int salesThousandths;
  final int otherOutThousandths;
  final int expectedWarehouseThousandths;
  final int expectedSalesThousandths;
  final int manualCountThousandths;
  final int differenceThousandths;
  final String? note;
  final DateTime createdAt;

  @override
  List<Object?> get props => [
    servicePointId,
    categoryId,
    productId,
    countTarget,
    scopeLabel,
    baseUnit,
    allowDecimals,
    entriesThousandths,
    salesThousandths,
    otherOutThousandths,
    expectedWarehouseThousandths,
    expectedSalesThousandths,
    manualCountThousandths,
    differenceThousandths,
    note,
    createdAt,
  ];
}

/// DAO de consultas agregadas exactas en SQL (milésimas y centavos) e historial de cuadres.
@DriftAccessor(tables: [Movements, Products, People, ReconciliationSnapshots])
class ReportsDao extends DatabaseAccessor<AppDatabase> with _$ReportsDaoMixin {
  ReportsDao(super.db);

  /// Suma cantidades y costos por producto, tipo y signo.
  Future<List<MovementAggregateRow>> getMovementTotalsByProduct(
    MovementSummaryFilterDaoParams filter,
  ) async {
    final whereClauses = <String>['m.service_point_id = ?'];
    final variables = <Variable<Object>>[
      Variable.withString(filter.servicePointId),
    ];

    if (filter.categoryId != null) {
      whereClauses.add('p.category_id = ?');
      variables.add(Variable.withString(filter.categoryId!));
    }
    if (filter.productId != null) {
      whereClauses.add('m.product_id = ?');
      variables.add(Variable.withString(filter.productId!));
    }
    if (filter.personId != null) {
      whereClauses.add('m.person_id = ?');
      variables.add(Variable.withString(filter.personId!));
    }
    if (filter.type != null) {
      whereClauses.add('m.type = ?');
      variables.add(Variable.withString(filter.type!.dbValue));
    }

    final sql =
        '''
      SELECT
        m.product_id,
        m.type,
        m.is_positive,
        COALESCE(SUM(m.quantity_thousandths), 0) AS total_quantity_thousandths,
        COALESCE(SUM(m.total_cost_cents), 0) AS total_cost_cents
      FROM movements m
      INNER JOIN products p ON p.id = m.product_id
      WHERE ${whereClauses.join(' AND ')}
      GROUP BY m.product_id, m.type, m.is_positive
      ORDER BY m.product_id ASC, m.type ASC, m.is_positive DESC
    ''';

    final rows = await customSelect(
      sql,
      variables: variables,
      readsFrom: {movements, products},
    ).get();

    return rows
        .map(
          (row) => MovementAggregateRow(
            productId: row.read<String>('product_id'),
            type: MovementType.fromDbValue(row.read<String>('type')),
            isPositive: row.read<bool>('is_positive'),
            totalQuantityThousandths: row.read<int>(
              'total_quantity_thousandths',
            ),
            totalCostCents: row.read<int>('total_cost_cents'),
          ),
        )
        .toList(growable: false);
  }

  /// Suma consumo interno agrupado por persona y producto.
  Future<List<PersonConsumptionRow>> getConsumptionByPerson({
    required String servicePointId,
    String? personId,
    String? sessionId,
    Set<String>? sessionIds,
    Set<String>? shiftIds,
    bool onlyWithoutSession = false,
  }) async {
    final whereClauses = <String>[
      'm.service_point_id = ?',
      'm.person_id IS NOT NULL',
      'm.type = ?',
    ];
    final variables = <Variable<Object>>[
      Variable.withString(servicePointId),
      Variable.withString(MovementType.internalUse.dbValue),
    ];

    if (personId != null) {
      whereClauses.add('m.person_id = ?');
      variables.add(Variable.withString(personId));
    }
    final effectiveSessionIds = <String>{...?sessionIds, ?sessionId};
    final effectiveShiftIds = <String>{...?shiftIds};
    final scopeClauses = <String>[];
    if (onlyWithoutSession) {
      scopeClauses.add('m.session_id IS NULL');
    }
    if (effectiveSessionIds.isNotEmpty) {
      final placeholders = List.filled(
        effectiveSessionIds.length,
        '?',
      ).join(', ');
      scopeClauses.add('m.session_id IN ($placeholders)');
      for (final id in effectiveSessionIds) {
        variables.add(Variable.withString(id));
      }
    }
    if (effectiveShiftIds.isNotEmpty) {
      final placeholders = List.filled(
        effectiveShiftIds.length,
        '?',
      ).join(', ');
      scopeClauses.add('m.shift_id IN ($placeholders)');
      for (final id in effectiveShiftIds) {
        variables.add(Variable.withString(id));
      }
    }
    if (scopeClauses.isNotEmpty) {
      whereClauses.add('(${scopeClauses.join(' OR ')})');
    }

    final sql =
        '''
      SELECT
        m.person_id,
        m.product_id,
        COALESCE(SUM(m.quantity_thousandths), 0) AS total_quantity_thousandths
      FROM movements m
      INNER JOIN people pe ON pe.id = m.person_id
      WHERE ${whereClauses.join(' AND ')}
      GROUP BY m.person_id, m.product_id
      ORDER BY pe.name ASC, m.product_id ASC
    ''';

    final rows = await customSelect(
      sql,
      variables: variables,
      readsFrom: {movements, people},
    ).get();

    return rows
        .map(
          (row) => PersonConsumptionRow(
            personId: row.read<String>('person_id'),
            productId: row.read<String>('product_id'),
            totalQuantityThousandths: row.read<int>(
              'total_quantity_thousandths',
            ),
          ),
        )
        .toList(growable: false);
  }

  /// Guarda una instantánea inmutable de cuadre (por categoría o general) en el historial.
  Future<ReconciliationSnapshotData> insertReconciliationSnapshot(
    CreateReconciliationSnapshotDaoParams params,
  ) {
    return into(reconciliationSnapshots).insertReturning(
      ReconciliationSnapshotsCompanion.insert(
        servicePointId: params.servicePointId,
        categoryId: Value(params.categoryId),
        productId: Value(params.productId),
        countTarget: Value(params.countTarget),
        scopeLabel: params.scopeLabel,
        baseUnit: params.baseUnit,
        allowDecimals: Value(params.allowDecimals),
        entriesThousandths: params.entriesThousandths,
        salesThousandths: params.salesThousandths,
        otherOutThousandths: params.otherOutThousandths,
        expectedWarehouseThousandths: params.expectedWarehouseThousandths,
        expectedSalesThousandths: params.expectedSalesThousandths,
        manualCountThousandths: params.manualCountThousandths,
        differenceThousandths: params.differenceThousandths,
        note: Value(params.note),
        createdAt: params.createdAt.toUtc(),
      ),
    );
  }

  /// Lista el historial de cuadres de un punto de servicio del más reciente al más antiguo.
  Future<List<ReconciliationSnapshotData>> getReconciliationSnapshots(
    String servicePointId,
  ) {
    return (select(reconciliationSnapshots)
          ..where((t) => t.servicePointId.equals(servicePointId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.createdAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .get();
  }
}

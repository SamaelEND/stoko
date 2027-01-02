import 'package:equatable/equatable.dart';

import '../../../../core/utils/day_filter.dart';
import '../../../../core/value_objects/money.dart';
import '../../../inventory/domain/utils/product_sku_generator.dart';
import '../../../inventory/domain/entities/movement_type.dart';
import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/domain/entities/work_shift.dart';
import '../entities/movement_log_entry.dart';

/// Criterios inmutables para filtrar el historial de ventas y devoluciones.
final class SalesHistoryFilterCriteria extends Equatable {
  const SalesHistoryFilterCriteria({
    this.dayFilter = const DayFilter.all(),
    this.selectedSessionIds = const {},
    this.selectedShiftIds = const {},
    this.filterWithoutSession = false,
    this.selectedCategoryIds = const {},
    this.searchQuery = '',
  });

  final DayFilter dayFilter;
  final Set<String> selectedSessionIds;
  final Set<String> selectedShiftIds;
  final bool filterWithoutSession;
  final Set<String> selectedCategoryIds;
  final String searchQuery;

  bool get hasSessionSelection =>
      selectedSessionIds.isNotEmpty ||
      selectedShiftIds.isNotEmpty ||
      filterWithoutSession;

  int get activeFilterCount =>
      (dayFilter.isActive ? 1 : 0) +
      selectedSessionIds.length +
      selectedShiftIds.length +
      (filterWithoutSession ? 1 : 0) +
      selectedCategoryIds.length;

  bool matchesSession(
    String? sessionId, {
    String? shiftId,
    Map<String, String> shiftSessionById = const {},
  }) {
    if (!hasSessionSelection) return true;
    if (sessionId == null) return filterWithoutSession;
    final hasShiftForSession = selectedShiftIds.any(
      (id) => shiftSessionById[id] == sessionId,
    );
    if (!selectedSessionIds.contains(sessionId) && !hasShiftForSession) {
      return false;
    }
    if (!hasShiftForSession) return true;
    return shiftId != null && selectedShiftIds.contains(shiftId);
  }

  @override
  List<Object?> get props => [
    dayFilter,
    selectedSessionIds,
    selectedShiftIds,
    filterWithoutSession,
    selectedCategoryIds,
    searchQuery,
  ];
}

/// Resultado evaluado del historial de ventas con contadores y totales exactos.
final class SalesHistoryResult {
  const SalesHistoryResult({
    required this.allSalesEntries,
    required this.filteredEntries,
    required this.visibleSessions,
    required this.countBySessionId,
    this.countByShiftId = const {},
    required this.withoutSessionCount,
    required this.countByCategory,
    required this.activeSalesCount,
    required this.returnsCount,
    required this.totalMoney,
    required this.hasMoney,
  });

  final List<MovementLogEntry> allSalesEntries;
  final List<MovementLogEntry> filteredEntries;
  final List<WorkSession> visibleSessions;
  final Map<String, int> countBySessionId;
  final Map<String, int> countByShiftId;
  final int withoutSessionCount;
  final Map<String, int> countByCategory;
  final int activeSalesCount;
  final int returnsCount;
  final Money totalMoney;
  final bool hasMoney;
}

/// Lógica pura de filtrado y agregación para `Reportes › Ventas`.
abstract final class SalesHistoryFilter {
  static bool isSalesHistoryType(MovementType type) =>
      type == MovementType.sale || type == MovementType.customerReturn;

  static SalesHistoryResult evaluate({
    required List<MovementLogEntry> allEntries,
    required List<WorkSession> workSessions,
    List<WorkShift> workShifts = const [],
    required SalesHistoryFilterCriteria criteria,
    String? timezoneId,
    DateTime? now,
  }) {
    final allSalesEntries = allEntries
        .where((e) => isSalesHistoryType(e.movement.type))
        .toList(growable: false);

    final sessionsById = <String, WorkSession>{
      for (final s in workSessions) s.id: s,
    };
    final shiftSessionById = <String, String>{
      for (final sh in workShifts) sh.id: sh.sessionId,
    };

    // Fecha operativa: si el movimiento pertenece a una sesión, usa `openedAt`
    // de la sesión (para jornadas que cruzan medianoche); si no, `createdAt`.
    DateTime businessDateFor(MovementLogEntry entry) {
      final sid = entry.movement.sessionId;
      if (sid != null) {
        final session = sessionsById[sid];
        if (session != null) return session.openedAt;
      }
      return entry.movement.createdAt;
    }

    // Entradas que cumplen el filtro de fecha operativa.
    final dayEntries = allSalesEntries
        .where(
          (e) => criteria.dayFilter.matches(
            businessDateFor(e),
            now: now,
            timezoneId: timezoneId,
          ),
        )
        .toList(growable: false);

    final countBySessionId = <String, int>{};
    final countByShiftId = <String, int>{};
    var withoutSessionCount = 0;
    for (final entry in dayEntries) {
      final sid = entry.movement.sessionId;
      if (sid == null) {
        withoutSessionCount++;
      } else {
        countBySessionId[sid] = (countBySessionId[sid] ?? 0) + 1;
      }
      final shid = entry.movement.shiftId;
      if (shid != null) {
        countByShiftId[shid] = (countByShiftId[shid] ?? 0) + 1;
      }
    }

    // Si hay fecha seleccionada, acota las sesiones mostradas a las que se
    // aperturaron ese día (o siguen seleccionadas).
    final visibleSessions = criteria.dayFilter.isActive
        ? workSessions
              .where(
                (s) =>
                    criteria.selectedSessionIds.contains(s.id) ||
                    criteria.dayFilter.matches(
                      s.openedAt,
                      now: now,
                      timezoneId: timezoneId,
                    ),
              )
              .toList(growable: false)
        : workSessions;

    final countByCategory = <String, int>{};
    for (final entry in dayEntries) {
      if (!criteria.matchesSession(
        entry.movement.sessionId,
        shiftId: entry.movement.shiftId,
        shiftSessionById: shiftSessionById,
      )) {
        continue;
      }
      countByCategory[entry.product.categoryId] =
          (countByCategory[entry.product.categoryId] ?? 0) + 1;
    }

    final query = criteria.searchQuery.trim().toLowerCase();
    final filtered = dayEntries
        .where((entry) {
          if (!criteria.matchesSession(
            entry.movement.sessionId,
            shiftId: entry.movement.shiftId,
            shiftSessionById: shiftSessionById,
          )) {
            return false;
          }
          if (criteria.selectedCategoryIds.isNotEmpty &&
              !criteria.selectedCategoryIds.contains(
                entry.product.categoryId,
              )) {
            return false;
          }
          if (query.isNotEmpty) {
            return ProductSkuGenerator.matchesSearchTokens(query, [
              entry.product.sku,
              entry.product.name,
              entry.movement.variantLabel,
              entry.categoryName,
              entry.movement.note,
              entry.person?.displayName ?? 'cliente general',
            ]);
          }
          return true;
        })
        .toList(growable: false);

    var activeSalesCount = 0;
    var returnsCount = 0;
    var totalMoney = Money.zero;
    var hasMoney = false;
    for (final entry in filtered) {
      final movement = entry.movement;
      if (movement.type == MovementType.sale) {
        activeSalesCount++;
        if (movement.totalCost != null) {
          totalMoney = totalMoney + movement.totalCost!;
          hasMoney = true;
        }
      } else if (movement.type == MovementType.customerReturn) {
        returnsCount++;
        if (movement.totalCost != null) {
          totalMoney = totalMoney - movement.totalCost!;
          hasMoney = true;
        }
      }
    }

    return SalesHistoryResult(
      allSalesEntries: allSalesEntries,
      filteredEntries: filtered,
      visibleSessions: visibleSessions,
      countBySessionId: countBySessionId,
      countByShiftId: countByShiftId,
      withoutSessionCount: withoutSessionCount,
      countByCategory: countByCategory,
      activeSalesCount: activeSalesCount,
      returnsCount: returnsCount,
      totalMoney: totalMoney,
      hasMoney: hasMoney,
    );
  }
}

import 'package:equatable/equatable.dart';

import '../../../../core/utils/period_filter.dart';
import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/domain/entities/work_shift.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/expense_summary.dart';
import '../../domain/repositories/expenses_repository.dart';

enum ExpensesStatus { initial, loading, loaded, failure }

/// Estado inmutable del módulo Gastos: filtros activos, lista, resumen,
/// categorías y sesiones/turnos del punto para el filtro y la preselección.
final class ExpensesState extends Equatable {
  const ExpensesState({
    this.status = ExpensesStatus.initial,
    this.servicePointId,
    this.timezoneId,
    this.period = const PeriodFilter.thisMonth(),
    this.selectedCategoryIds = const {},
    this.selectedPersonIds = const {},
    this.selectedSessionIds = const {},
    this.searchText = '',
    this.expenses = const [],
    this.summary,
    this.categories = const [],
    this.workSessions = const [],
    this.workShifts = const [],
    this.isSubmitting = false,
    this.errorMessage,
  });

  final ExpensesStatus status;
  final String? servicePointId;
  final String? timezoneId;
  final PeriodFilter period;
  final Set<String> selectedCategoryIds;
  final Set<String> selectedPersonIds;
  final Set<String> selectedSessionIds;
  final String searchText;
  final List<Expense> expenses;
  final ExpenseSummary? summary;
  final List<ExpenseCategory> categories;
  final List<WorkSession> workSessions;
  final List<WorkShift> workShifts;
  final bool isSubmitting;
  final String? errorMessage;

  /// Filtros del panel activos respecto al período y valores por defecto.
  int get activeFilterCount {
    var count = 0;
    if (period.kind != PeriodFilterKind.thisMonth) count++;
    if (selectedCategoryIds.isNotEmpty) count++;
    if (selectedPersonIds.isNotEmpty) count++;
    if (selectedSessionIds.isNotEmpty) count++;
    return count;
  }

  WorkSession? get openWorkSession {
    for (final session in workSessions) {
      if (session.isOpen) return session;
    }
    return null;
  }

  WorkShift? get openWorkShift {
    final openSession = openWorkSession;
    if (openSession == null) return null;
    for (final shift in workShifts) {
      if (shift.sessionId == openSession.id && shift.isOpen) return shift;
    }
    return null;
  }

  /// Persona del turno abierto para preseleccionar "Registró".
  String? get suggestedRegisteredByPersonId => openWorkShift?.personId;

  /// Construye los parámetros de consulta resolviendo el período en la zona del punto.
  ExpenseFilterParams toFilterParams({DateTime? now}) {
    final range = period.resolveRange(now: now, timezoneId: timezoneId);
    final query = searchText.trim();
    return ExpenseFilterParams(
      servicePointId: servicePointId ?? '',
      categoryIds: selectedCategoryIds,
      personIds: selectedPersonIds,
      sessionIds: selectedSessionIds,
      fromDate: range?.from,
      toDate: range?.to,
      searchText: query.isEmpty ? null : query,
    );
  }

  ExpensesState copyWith({
    ExpensesStatus? status,
    String? servicePointId,
    bool clearServicePointId = false,
    String? timezoneId,
    bool clearTimezoneId = false,
    PeriodFilter? period,
    Set<String>? selectedCategoryIds,
    Set<String>? selectedPersonIds,
    Set<String>? selectedSessionIds,
    String? searchText,
    List<Expense>? expenses,
    ExpenseSummary? summary,
    bool clearSummary = false,
    List<ExpenseCategory>? categories,
    List<WorkSession>? workSessions,
    List<WorkShift>? workShifts,
    bool? isSubmitting,
    String? errorMessage,
    bool clearError = false,
  }) {
    return ExpensesState(
      status: status ?? this.status,
      servicePointId: clearServicePointId
          ? null
          : (servicePointId ?? this.servicePointId),
      timezoneId: clearTimezoneId ? null : (timezoneId ?? this.timezoneId),
      period: period ?? this.period,
      selectedCategoryIds: selectedCategoryIds ?? this.selectedCategoryIds,
      selectedPersonIds: selectedPersonIds ?? this.selectedPersonIds,
      selectedSessionIds: selectedSessionIds ?? this.selectedSessionIds,
      searchText: searchText ?? this.searchText,
      expenses: expenses ?? this.expenses,
      summary: clearSummary ? null : (summary ?? this.summary),
      categories: categories ?? this.categories,
      workSessions: workSessions ?? this.workSessions,
      workShifts: workShifts ?? this.workShifts,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    servicePointId,
    timezoneId,
    period,
    selectedCategoryIds,
    selectedPersonIds,
    selectedSessionIds,
    searchText,
    expenses,
    summary,
    categories,
    workSessions,
    workShifts,
    isSubmitting,
    errorMessage,
  ];
}

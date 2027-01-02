import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/result.dart';
import '../../../../core/utils/period_filter.dart';
import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/domain/entities/work_shift.dart';
import '../../../service_points/domain/usecases/service_point_usecases.dart';
import '../../domain/entities/expense.dart';
import '../../domain/entities/expense_category.dart';
import '../../domain/entities/expense_summary.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../../domain/usecases/expense_category_usecases.dart';
import '../../domain/usecases/expense_usecases.dart';
import 'expenses_state.dart';

/// Cubit del módulo Gastos: historial con filtros de período, categorías,
/// persona y sesión + resumen agregado + CRUD de gastos y categorías.
class ExpensesCubit extends Cubit<ExpensesState> {
  ExpensesCubit({
    required this._getExpenses,
    required this._getExpenseSummary,
    required this._createExpense,
    required this._updateExpense,
    required this._deleteExpense,
    required this._getExpenseCategories,
    this._getExpenseCategoryCodes,
    required this._createExpenseCategory,
    required this._updateExpenseCategory,
    this._getWorkSessions,
    this._getWorkShifts,
    DateTime Function()? now,
  }) : _now = now ?? DateTime.now,
       super(const ExpensesState());

  final GetExpensesUseCase _getExpenses;
  final GetExpenseSummaryUseCase _getExpenseSummary;
  final CreateExpenseUseCase _createExpense;
  final UpdateExpenseUseCase _updateExpense;
  final DeleteExpenseUseCase _deleteExpense;
  final GetExpenseCategoriesUseCase _getExpenseCategories;
  final GetExpenseCategoryCodesUseCase? _getExpenseCategoryCodes;
  final CreateExpenseCategoryUseCase _createExpenseCategory;
  final UpdateExpenseCategoryUseCase _updateExpenseCategory;
  final GetWorkSessionsUseCase? _getWorkSessions;
  final GetWorkShiftsUseCase? _getWorkShifts;
  final DateTime Function() _now;

  /// Carga categorías, sesiones/turnos del punto y el historial con resumen.
  Future<void> loadForServicePoint(
    String? servicePointId, {
    String? timezoneId,
  }) async {
    if (servicePointId == null) {
      // Las categorías son globales: deben seguir disponibles sin punto activo.
      emit(
        state.copyWith(
          status: ExpensesStatus.loading,
          clearServicePointId: true,
          clearTimezoneId: true,
          selectedSessionIds: const <String>{},
          expenses: const [],
          clearSummary: true,
          categories: const [],
          workSessions: const [],
          workShifts: const [],
          clearError: true,
        ),
      );
      await _loadCategoriesOnly();
      return;
    }

    final changedPoint = state.servicePointId != servicePointId;
    emit(
      state.copyWith(
        status: ExpensesStatus.loading,
        servicePointId: servicePointId,
        timezoneId: timezoneId,
        clearTimezoneId: timezoneId == null,
        selectedSessionIds: changedPoint
            ? const <String>{}
            : state.selectedSessionIds,
        clearError: true,
      ),
    );

    try {
      final categoriesRes = await _getExpenseCategories();
      final (sessionsRes, shiftsRes) = await (
        _getWorkSessions != null
            ? _getWorkSessions(servicePointId)
            : Future.value(const Success<List<WorkSession>>([])),
        _getWorkShifts != null
            ? _getWorkShifts(servicePointId)
            : Future.value(const Success<List<WorkShift>>([])),
      ).wait;
      if (isClosed || state.servicePointId != servicePointId) return;

      if (categoriesRes case FailureResult(:final failure)) {
        emit(
          state.copyWith(
            status: ExpensesStatus.failure,
            errorMessage: failure.message,
          ),
        );
        return;
      }

      final categories =
          (categoriesRes as Success<List<ExpenseCategory>>).value;
      emit(
        state.copyWith(
          categories: categories,
          workSessions: sessionsRes is Success<List<WorkSession>>
              ? sessionsRes.value
              : const [],
          workShifts: shiftsRes is Success<List<WorkShift>>
              ? shiftsRes.value
              : const [],
        ),
      );

      await _reloadEntries();
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: ExpensesStatus.failure,
          errorMessage: 'No se pudieron cargar los gastos: $error',
        ),
      );
    }
  }

  /// Re-consulta categorías globales y, si hay punto activo, historial y resumen.
  Future<void> reload() async {
    if (state.servicePointId == null) {
      emit(state.copyWith(status: ExpensesStatus.loading, clearError: true));
      await _loadCategoriesOnly();
      return;
    }
    await _reloadEntries();
  }

  Future<void> setPeriod(PeriodFilter period) async {
    if (state.period == period) return;
    emit(state.copyWith(period: period, clearError: true));
    await _reloadEntries();
  }

  Future<void> setCategoryIds(Set<String> categoryIds) async {
    emit(
      state.copyWith(
        selectedCategoryIds: Set.unmodifiable(categoryIds),
        clearError: true,
      ),
    );
    await _reloadEntries();
  }

  Future<void> setPersonIds(Set<String> personIds) async {
    emit(
      state.copyWith(
        selectedPersonIds: Set.unmodifiable(personIds),
        clearError: true,
      ),
    );
    await _reloadEntries();
  }

  Future<void> setSessionIds(Set<String> sessionIds) async {
    emit(
      state.copyWith(
        selectedSessionIds: Set.unmodifiable(sessionIds),
        clearError: true,
      ),
    );
    await _reloadEntries();
  }

  Future<void> setSearchText(String text) async {
    if (state.searchText == text) return;
    emit(state.copyWith(searchText: text, clearError: true));
    await _reloadEntries();
  }

  /// Restablece el filtro por defecto: mes actual y sin filtros adicionales.
  Future<void> clearFilters() async {
    emit(
      state.copyWith(
        period: const PeriodFilter.thisMonth(),
        selectedCategoryIds: const {},
        selectedPersonIds: const {},
        selectedSessionIds: const {},
        searchText: '',
        clearError: true,
      ),
    );
    await _reloadEntries();
  }

  /// Devuelve `null` si se guardó correctamente o el mensaje de error.
  Future<String?> createExpense(CreateExpenseParams params) {
    return _submitAndReload(() => _createExpense(params));
  }

  Future<String?> updateExpense(UpdateExpenseParams params) {
    return _submitAndReload(() => _updateExpense(params));
  }

  Future<String?> deleteExpense(String id) {
    return _submitAndReload(() => _deleteExpense(id));
  }

  Future<String?> createCategory(CreateExpenseCategoryParams params) {
    return _submitCategoryAndReload(() => _createExpenseCategory(params));
  }

  Future<String?> updateCategory(UpdateExpenseCategoryParams params) {
    return _submitCategoryAndReload(() => _updateExpenseCategory(params));
  }

  Future<String?> toggleCategoryActive(ExpenseCategory category) {
    return updateCategory(
      UpdateExpenseCategoryParams(
        id: category.id,
        code: category.code,
        name: category.name,
        description: category.description,
        isActive: !category.isActive,
      ),
    );
  }

  /// Consulta en BD los códigos actuales para sugerir el siguiente incremental.
  Future<List<String>> loadCategoryCodes() async {
    if (_getExpenseCategoryCodes != null) {
      final result = await _getExpenseCategoryCodes();
      if (result case Success(:final value)) {
        return value;
      }
    }
    return state.categories.map((c) => c.code).toList(growable: false);
  }

  Future<String?> _submitAndReload(
    Future<Result<Object?>> Function() action,
  ) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));
    final result = await action();
    if (isClosed) {
      return switch (result) {
        FailureResult(:final failure) => failure.message,
        Success() => null,
      };
    }
    switch (result) {
      case FailureResult(:final failure):
        emit(state.copyWith(isSubmitting: false));
        return failure.message;
      case Success():
        emit(state.copyWith(isSubmitting: false));
        await _reloadEntries();
        return null;
    }
  }

  Future<String?> _submitCategoryAndReload(
    Future<Result<ExpenseCategory>> Function() action,
  ) async {
    if (state.isSubmitting) return null;
    emit(state.copyWith(isSubmitting: true, clearError: true));
    final result = await action();
    if (isClosed) {
      return switch (result) {
        FailureResult(:final failure) => failure.message,
        Success() => null,
      };
    }
    switch (result) {
      case FailureResult(:final failure):
        emit(state.copyWith(isSubmitting: false));
        return failure.message;
      case Success():
        final categoriesRes = await _getExpenseCategories();
        if (isClosed) return null;
        emit(
          state.copyWith(
            isSubmitting: false,
            categories: categoriesRes is Success<List<ExpenseCategory>>
                ? categoriesRes.value
                : state.categories,
          ),
        );
        await _reloadEntries();
        return null;
    }
  }

  Future<void> _loadCategoriesOnly() async {
    final categoriesRes = await _getExpenseCategories();
    if (isClosed) return;
    if (categoriesRes case FailureResult(:final failure)) {
      emit(
        state.copyWith(
          status: ExpensesStatus.failure,
          errorMessage: failure.message,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: ExpensesStatus.loaded,
        categories: (categoriesRes as Success<List<ExpenseCategory>>).value,
        clearError: true,
      ),
    );
  }

  Future<void> _reloadEntries() async {
    final pointId = state.servicePointId;
    if (pointId == null) return;
    final filter = state.toFilterParams(now: _now());
    final (expensesRes, summaryRes) = await (
      _getExpenses(filter),
      _getExpenseSummary(filter),
    ).wait;
    if (isClosed || state.servicePointId != pointId) return;

    if (expensesRes case FailureResult(:final failure)) {
      emit(
        state.copyWith(
          status: ExpensesStatus.failure,
          errorMessage: failure.message,
        ),
      );
      return;
    }
    if (summaryRes case FailureResult(:final failure)) {
      emit(
        state.copyWith(
          status: ExpensesStatus.failure,
          errorMessage: failure.message,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: ExpensesStatus.loaded,
        expenses: (expensesRes as Success<List<Expense>>).value,
        summary: (summaryRes as Success<ExpenseSummary>).value,
        clearError: true,
      ),
    );
  }
}

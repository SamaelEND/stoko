import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../core/presentation/widgets/app_page_header.dart';
import '../../../../core/presentation/widgets/app_speed_dial_fab.dart';
import '../../../../core/presentation/widgets/card_grid.dart';
import '../../../../core/presentation/widgets/content_bounds.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/extensions/notification_utils.dart';
import '../../../../core/utils/responsive.dart';
import '../../../inventory/presentation/cubit/catalogs_cubit.dart';
import '../../../service_points/domain/entities/service_point.dart';
import '../../../service_points/presentation/cubit/service_points_cubit.dart';
import '../../../service_points/presentation/cubit/service_points_state.dart';
import '../../domain/entities/expense.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../cubit/expenses_cubit.dart';
import '../cubit/expenses_state.dart';
import '../widgets/expenses/expense_cards.dart';
import '../widgets/expenses/expense_detail_sheet.dart';
import '../widgets/expenses/expense_filter_anchor.dart';
import '../widgets/expenses/expense_form_dialog.dart';
import '../widgets/expenses/expenses_table.dart';

/// Historial de gastos del punto seleccionado (ámbito local): filtros por
/// período/categoría/persona/sesión, resumen con desglose y CRUD completo.
class ExpensesDashboardView extends StatefulWidget {
  const ExpensesDashboardView({
    super.key,
    required this.onGoToServicePoints,
    this.onGoToCategories,
  });

  final VoidCallback onGoToServicePoints;
  final VoidCallback? onGoToCategories;

  @override
  State<ExpensesDashboardView> createState() => _ExpensesDashboardViewState();
}

class _ExpensesDashboardViewState extends State<ExpensesDashboardView> {
  final _searchController = TextEditingController();
  Timer? _searchDebounce;
  String? _localPointId;
  String? _loadedPointId;
  bool _hasSyncedActivePoint = false;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _syncWithActivePoint(String? targetId, String? timezoneId) {
    // El primer estado sin punto activo (null == null) también debe disparar
    // la carga de categorías globales para no dejar la vista en carga infinita.
    if (_hasSyncedActivePoint && _loadedPointId == targetId) return;
    _hasSyncedActivePoint = true;
    _loadedPointId = targetId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<ExpensesCubit>().loadForServicePoint(
        targetId,
        timezoneId: timezoneId,
      );
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 250), () {
      if (!mounted) return;
      context.read<ExpensesCubit>().setSearchText(value);
    });
  }

  void _clearSearchAndFilters() {
    _searchController.clear();
    context.read<ExpensesCubit>().clearFilters();
  }

  Future<void> _openForm(BuildContext context, {Expense? expense}) async {
    final cubit = context.read<ExpensesCubit>();
    final state = cubit.state;
    final pointId = state.servicePointId;
    if (pointId == null) return;

    final activeCategories = state.categories
        .where((c) => c.isActive)
        .toList(growable: false);
    if (expense == null && activeCategories.isEmpty) {
      context.showNotificationWarning(
        message:
            'Crea primero una categoría de gasto activa para registrar gastos.',
      );
      return;
    }

    final people = context
        .read<CatalogsCubit>()
        .state
        .people
        .where((p) => p.isActive)
        .toList(growable: false);
    final saved = await showExpenseFormDialog(
      context: context,
      initialExpense: expense,
      categories: state.categories,
      people: people,
      suggestedRegisteredByPersonId: state.suggestedRegisteredByPersonId,
      onSave: (values) {
        if (expense == null) {
          return cubit.createExpense(
            CreateExpenseParams(
              concept: values.concept,
              amount: values.amount,
              categoryId: values.categoryId,
              servicePointId: pointId,
              personId: values.personId,
              registeredByPersonId: values.registeredByPersonId,
              note: values.note,
              createdAt: DateTime.now().toUtc(),
            ),
          );
        }
        return cubit.updateExpense(
          UpdateExpenseParams(
            id: expense.id,
            concept: values.concept,
            amount: values.amount,
            categoryId: values.categoryId,
            personId: values.personId,
            registeredByPersonId: values.registeredByPersonId,
            note: values.note,
          ),
        );
      },
    );
    if (saved == true && context.mounted) {
      context.showNotificationSuccess(
        message: expense == null ? 'Gasto registrado.' : 'Gasto actualizado.',
      );
    }
  }

  Future<void> _openDetail(
    BuildContext context,
    Expense expense,
    ServicePoint activePoint,
  ) async {
    await showExpenseDetailSheet(
      context: context,
      expense: expense,
      timezoneId: activePoint.timezone,
      onEdit: () {
        if (context.mounted) _openForm(context, expense: expense);
      },
      onDelete: () {
        if (context.mounted) _confirmDelete(context, expense);
      },
    );
  }

  Future<void> _confirmDelete(BuildContext context, Expense expense) async {
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: 'Eliminar gasto',
      message:
          '¿Deseas eliminar el gasto "${expense.concept}" por ${expense.amount.format()}? Esta acción no se puede deshacer.',
      confirmLabel: 'Eliminar',
      isDestructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final error = await context.read<ExpensesCubit>().deleteExpense(expense.id);
    if (!context.mounted) return;
    if (error != null) {
      context.showNotificationError(message: error);
    } else {
      context.showNotificationSuccess(message: 'Gasto eliminado.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final servicePointsState = context.watch<ServicePointsCubit>().state;
    final effectiveId = _localPointId ?? servicePointsState.activePointId;
    final activePoint =
        servicePointsState.servicePoints
            .where((p) => p.id == effectiveId)
            .firstOrNull ??
        servicePointsState.activePoint;

    _syncWithActivePoint(activePoint?.id, activePoint?.timezone);

    if (servicePointsState.status == ServicePointsStatus.initial ||
        servicePointsState.status == ServicePointsStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (activePoint == null) {
      return Column(
        children: [
          AppPageHeader(
            sectionLabel: 'Operación',
            title: 'Gastos',
            onManageServicePoints: widget.onGoToServicePoints,
          ),
          Expanded(
            child: ContentBounds(
              child: GenericEmptyState(
                icon: Icons.storefront_outlined,
                title: 'Selecciona o crea un punto de servicio',
                subtitle: 'Necesitas un punto de servicio activo para registrar y consultar gastos.',
                actionLabel: 'Ir a puntos de servicio',
                onAction: widget.onGoToServicePoints,
              ),
            ),
          ),
        ],
      );
    }

    return BlocListener<ServicePointsCubit, ServicePointsState>(
      listenWhen: (prev, curr) => prev.activePointId != curr.activePointId,
      listener: (context, _) {
        if (_localPointId != null) {
          setState(() => _localPointId = null);
        }
      },
      child: BlocBuilder<ExpensesCubit, ExpensesState>(
        builder: (context, state) {
          final isSyncing =
              state.status == ExpensesStatus.initial ||
              state.servicePointId != activePoint.id;
          if (isSyncing) {
            return const Center(child: CircularProgressIndicator());
          }

          final compact = context.isCompact;
          final countLabel = state.expenses.length == 1 ? 'gasto' : 'gastos';
          final timezoneId = activePoint.timezone;
          final activePeople = context
              .watch<CatalogsCubit>()
              .state
              .people
              .where((p) => p.isActive)
              .toList(growable: false);
          final cubit = context.read<ExpensesCubit>();

          final toolbar = AppListToolbar(
            activeFilters: ExpenseFilterAnchor.buildActiveChips(
              period: state.period,
              selectedCategoryIds: state.selectedCategoryIds,
              categories: state.categories,
              selectedPersonIds: state.selectedPersonIds,
              people: activePeople,
              selectedSessionIds: state.selectedSessionIds,
              workSessions: state.workSessions,
              timezoneId: timezoneId,
              onPeriodChanged: cubit.setPeriod,
              onCategoryIdsChanged: cubit.setCategoryIds,
              onPersonIdsChanged: cubit.setPersonIds,
              onSessionIdsChanged: cubit.setSessionIds,
            ),
            onClearFilters: () {
              _searchController.clear();
              cubit.clearFilters();
            },
            searchBar: SmartSearchBar(
              controller: _searchController,
              labelText: 'Buscar concepto, nota o categoría',
              onChanged: _onSearchChanged,
            ),
            filterAnchor: ExpenseFilterAnchor(
              period: state.period,
              selectedCategoryIds: state.selectedCategoryIds,
              categories: state.categories,
              people: activePeople,
              selectedPersonIds: state.selectedPersonIds,
              selectedSessionIds: state.selectedSessionIds,
              workSessions: state.workSessions,
              expenses: state.expenses,
              timezoneId: timezoneId,
              onPeriodChanged: cubit.setPeriod,
              onCategoryIdsChanged: cubit.setCategoryIds,
              onPersonIdsChanged: cubit.setPersonIds,
              onSessionIdsChanged: cubit.setSessionIds,
              onClearAll: () {
                _searchController.clear();
                cubit.clearFilters();
              },
            ),
          );

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            floatingActionButton: compact
                ? AppSpeedDialFab(
                    heroTag: 'fab_expenses',
                    isDisabled: state.isSubmitting,
                    actions: [
                      AppSpeedDialAction(
                        icon: Icons.add_rounded,
                        label: 'Nuevo gasto',
                        onTap: () => _openForm(context),
                      ),
                    ],
                  )
                : null,
            body: Column(
              children: [
                AppPageHeader(
                  sectionLabel: 'Operación',
                  title: 'Gastos',
                  showServicePointPill: true,
                  selectedServicePointId: activePoint.id,
                  onServicePointSelected: (id) {
                    if (id == activePoint.id) return;
                    final point = servicePointsState.servicePoints
                        .where((p) => p.id == id)
                        .firstOrNull;
                    setState(() {
                      _localPointId = id;
                      _loadedPointId = id;
                      _hasSyncedActivePoint = true;
                    });
                    context.read<ExpensesCubit>().loadForServicePoint(
                      id,
                      timezoneId: point?.timezone,
                    );
                  },
                  subtitle: '${state.expenses.length} $countLabel',
                  onManageServicePoints: widget.onGoToServicePoints,
                  actions: [
                    if (!compact)
                      FilledButton.icon(
                        onPressed: state.isSubmitting
                            ? null
                            : () => _openForm(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Agregar'),
                      ),
                  ],
                ),
                Expanded(
                  child: ContentBounds(
                    child: _buildBody(
                      context: context,
                      toolbar: toolbar,
                      state: state,
                      activePoint: activePoint,
                      timezoneId: timezoneId,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required Widget toolbar,
    required ExpensesState state,
    required ServicePoint activePoint,
    required String? timezoneId,
  }) {
    if (state.status == ExpensesStatus.failure) {
      return GenericEmptyState(
        icon: Icons.error_outline_rounded,
        title: 'No se pudieron cargar los gastos',
        subtitle: state.errorMessage ?? 'Ocurrió un error al consultar.',
        actionLabel: 'Reintentar',
        onAction: () => context.read<ExpensesCubit>().reload(),
        isError: true,
      );
    }

    final hasExtraFilters =
        state.activeFilterCount > 0 || state.searchText.trim().isNotEmpty;
    Widget? emptyState;
    if (state.expenses.isEmpty) {
      if (state.categories.where((c) => c.isActive).isEmpty) {
        emptyState = GenericEmptyState(
          icon: Icons.category_outlined,
          title: 'Configura tus categorías de gasto',
          subtitle: 'Necesitas al menos una categoría de gasto activa para registrar salidas de dinero.',
          actionLabel: widget.onGoToCategories != null
              ? 'Ir a categorías'
              : null,
          onAction: widget.onGoToCategories,
        );
      } else if (hasExtraFilters) {
        emptyState = GenericEmptyState(
          icon: Icons.search_off_rounded,
          title: 'Sin gastos con estos filtros',
          subtitle: 'No hay gastos que coincidan con el período, la búsqueda o los filtros activos.',
          actionLabel: 'Limpiar filtros',
          onAction: _clearSearchAndFilters,
        );
      } else {
        emptyState = GenericEmptyState(
          icon: Icons.payments_outlined,
          title: 'Aún no hay gastos en ${activePoint.name}',
          subtitle: 'Registra tus gastos operativos para consultar el total del día, semana, mes o año.',
          actionLabel: 'Registrar gasto',
          onAction: () => _openForm(context),
        );
      }
    }

    final periodLabel = state.period.formatLabel(
      now: DateTime.now(),
      timezoneId: timezoneId,
    );
    final summaryCard = ExpenseSummaryCard(
      summary: state.summary,
      periodLabel: periodLabel,
    );

    if (!context.isCompact) {
      return ListView(
        children: [
          toolbar,
          const SizedBox(height: AppInsets.md),
          summaryCard,
          const SizedBox(height: AppInsets.md),
          emptyState ??
              ExpensesTable(
                expenses: state.expenses,
                timezoneId: timezoneId,
                onTap: (expense) => _openDetail(context, expense, activePoint),
              ),
        ],
      );
    }

    Widget buildCard(BuildContext context, int index) {
      final expense = state.expenses[index];
      return ExpenseCard(
        expense: expense,
        timezoneId: timezoneId,
        onTap: () => _openDetail(context, expense, activePoint),
      );
    }

    return CardGrid(
      header: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          toolbar,
          const SizedBox(height: AppInsets.md),
          summaryCard,
        ],
      ),
      itemCount: emptyState != null ? 0 : state.expenses.length,
      emptyState: emptyState,
      horizontalCard: buildCard,
      verticalCard: buildCard,
    );
  }
}

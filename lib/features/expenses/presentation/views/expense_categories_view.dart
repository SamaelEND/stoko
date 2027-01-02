import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../core/presentation/popovers/app_filter_panel_components.dart';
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
import '../../domain/entities/expense_category.dart';
import '../../domain/repositories/expenses_repository.dart';
import '../cubit/expenses_cubit.dart';
import '../cubit/expenses_state.dart';
import '../widgets/categories/expense_category_form_dialog.dart';
import '../widgets/categories/expense_category_widgets.dart';

/// Vista CRUD de categorías de gasto (catálogo global, móvil y escritorio).
class ExpenseCategoriesView extends StatefulWidget {
  const ExpenseCategoriesView({super.key, this.onGoToServicePoints});

  final VoidCallback? onGoToServicePoints;

  @override
  State<ExpenseCategoriesView> createState() => _ExpenseCategoriesViewState();
}

class _ExpenseCategoriesViewState extends State<ExpenseCategoriesView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showInactive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount => _showInactive ? 1 : 0;

  Future<void> _openForm(
    BuildContext context, {
    ExpenseCategory? category,
  }) async {
    final cubit = context.read<ExpensesCubit>();
    final existingCodes = category == null
        ? await cubit.loadCategoryCodes()
        : const <String>[];
    if (!context.mounted) return;
    final saved = await showExpenseCategoryFormDialog(
      context: context,
      initialCategory: category,
      existingCodes: existingCodes,
      onSave: (name, code, description, isActive) {
        if (category == null) {
          return cubit.createCategory(
            CreateExpenseCategoryParams(
              name: name,
              code: code,
              description: description,
              isActive: isActive,
            ),
          );
        }
        return cubit.updateCategory(
          UpdateExpenseCategoryParams(
            id: category.id,
            code: code,
            name: name,
            description: description,
            isActive: isActive,
          ),
        );
      },
    );
    if (saved == true && context.mounted) {
      context.showNotificationSuccess(
        message: category == null
            ? 'Categoría de gasto creada.'
            : 'Categoría de gasto actualizada.',
      );
    }
  }

  Future<void> _toggleActive(
    BuildContext context,
    ExpenseCategory category,
  ) async {
    final willDeactivate = category.isActive;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: willDeactivate
          ? 'Desactivar categoría de gasto'
          : 'Activar categoría de gasto',
      message: willDeactivate
          ? '¿Deseas desactivar la categoría "${category.name}"? Dejará de mostrarse al registrar nuevos gastos, pero los existentes conservarán su historial.'
          : '¿Deseas reactivar la categoría "${category.name}"? Volverá a estar disponible para registrar gastos.',
      confirmLabel: willDeactivate ? 'Desactivar' : 'Activar',
      isDestructive: willDeactivate,
    );
    if (!confirmed || !context.mounted) return;

    final error = await context.read<ExpensesCubit>().toggleCategoryActive(
      category,
    );
    if (!context.mounted) return;
    if (error != null) {
      context.showNotificationError(message: error);
    } else {
      context.showNotificationSuccess(
        message: willDeactivate
            ? 'Categoría de gasto desactivada.'
            : 'Categoría de gasto activa.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpensesCubit, ExpensesState>(
      builder: (context, state) {
        if (state.status == ExpensesStatus.initial ||
            state.status == ExpensesStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == ExpensesStatus.failure) {
          return GenericEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'No se pudieron cargar las categorías',
            subtitle: state.errorMessage ?? 'Ocurrió un error al consultar.',
            actionLabel: 'Reintentar',
            onAction: () => context.read<ExpensesCubit>().reload(),
            isError: true,
          );
        }

        final query = _searchQuery.trim().toLowerCase();
        final filtered = state.categories
            .where((category) {
              if (!_showInactive && !category.isActive) return false;
              if (query.isNotEmpty) {
                return category.name.toLowerCase().contains(query) ||
                    category.code.toLowerCase().contains(query) ||
                    (category.description?.toLowerCase().contains(query) ??
                        false);
              }
              return true;
            })
            .toList(growable: false);

        final compact = context.isCompact;
        final countLabel = filtered.length == 1 ? 'categoría' : 'categorías';
        final toolbar = AppListToolbar(
          activeFilters: [
            if (_showInactive)
              AppActiveFilterChip(
                label: 'Todas',
                onRemove: () => setState(() => _showInactive = false),
              ),
          ],
          onClearFilters: () => setState(() => _showInactive = false),
          searchBar: SmartSearchBar(
            controller: _searchController,
            labelText: 'Buscar categoría de gasto',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          filterAnchor: AdaptiveFilterAnchor(
            activeCount: _activeFilterCount,
            sheetTitle: 'Filtrar categorías de gasto',
            contentBuilder: (filterContext, close) {
              return StatefulBuilder(
                builder: (context, setPanelState) {
                  return AppFilterPanelFrame(
                    title: 'Filtros',
                    activeCount: _activeFilterCount,
                    filteredCount: filtered.length,
                    totalCount: state.categories.length,
                    onClearAll: () {
                      setState(() => _showInactive = false);
                      setPanelState(() {});
                    },
                    onClose: close,
                    children: [
                      const AppFilterSectionLabel(label: 'Visibilidad'),
                      const SizedBox(height: AppInsets.sm),
                      AppFilterSegmentedBar<bool>(
                        selected: _showInactive,
                        options: const [
                          (false, 'Solo activas'),
                          (true, 'Todas'),
                        ],
                        onChanged: (value) {
                          setState(() => _showInactive = value);
                          setPanelState(() {});
                        },
                      ),
                    ],
                  );
                },
              );
            },
          ),
        );

        return Scaffold(
          backgroundColor: Theme.of(context).scaffoldBackgroundColor,
          floatingActionButton: compact
              ? AppSpeedDialFab(
                  heroTag: 'fab_expense_categories',
                  isDisabled: state.isSubmitting,
                  actions: [
                    AppSpeedDialAction(
                      icon: Icons.add_rounded,
                      label: 'Nueva categoría',
                      onTap: () => _openForm(context),
                    ),
                  ],
                )
              : null,
          body: Column(
            children: [
              AppPageHeader(
                sectionLabel: 'Gastos',
                title: 'Categorías de gasto',
                subtitle: '${filtered.length} $countLabel',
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
                    header: toolbar,
                    state: state,
                    filtered: filtered,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody({
    required BuildContext context,
    required Widget header,
    required ExpensesState state,
    required List<ExpenseCategory> filtered,
  }) {
    Widget? emptyState;
    if (state.categories.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.category_outlined,
        title: 'Aún no hay categorías de gasto',
        subtitle: 'Crea categorías como Insumos, Transporte o Servicios para clasificar tus gastos.',
        actionLabel: 'Crear categoría',
        onAction: () => _openForm(context),
      );
    } else if (filtered.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.search_off_rounded,
        title: 'Sin resultados',
        subtitle: 'Ninguna categoría coincide con tu búsqueda.',
        actionLabel: 'Limpiar búsqueda',
        onAction: () {
          _searchController.clear();
          setState(() {
            _searchQuery = '';
            _showInactive = false;
          });
        },
      );
    }

    if (!context.isCompact) {
      return ListView(
        children: [
          header,
          const SizedBox(height: AppInsets.md),
          emptyState ??
              ExpenseCategoriesTable(
                categories: filtered,
                isBusy: state.isSubmitting,
                onEdit: (category) => _openForm(context, category: category),
                onToggleActive: (category) => _toggleActive(context, category),
              ),
        ],
      );
    }

    Widget buildCard(BuildContext context, int index) {
      final category = filtered[index];
      return ExpenseCategoryCard(
        category: category,
        isBusy: state.isSubmitting,
        onEdit: () => _openForm(context, category: category),
        onToggleActive: () => _toggleActive(context, category),
      );
    }

    return CardGrid(
      header: header,
      itemCount: emptyState != null ? 0 : filtered.length,
      emptyState: emptyState,
      horizontalCard: buildCard,
      verticalCard: buildCard,
    );
  }
}

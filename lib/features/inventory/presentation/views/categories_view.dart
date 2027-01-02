import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../core/presentation/widgets/app_data_table_card.dart';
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
import '../../domain/entities/category.dart';
import '../../domain/repositories/catalogs_repository.dart';
import '../cubit/catalogs_cubit.dart';
import '../cubit/catalogs_state.dart';
import '../widgets/catalog_cards.dart';
import '../widgets/categories/category_form_dialog.dart';
import '../widgets/categories/category_widgets.dart';

/// Vista CRUD de categorías con conteo de productos y panel adaptativo de filtros.
class CategoriesView extends StatefulWidget {
  const CategoriesView({super.key, this.onGoToServicePoints});

  final VoidCallback? onGoToServicePoints;

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  bool _showInactive = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount => _showInactive ? 1 : 0;

  Future<void> _openForm(BuildContext context, {Category? category}) async {
    final cubit = context.read<CatalogsCubit>();
    final existingCodes = category == null
        ? await cubit.loadCategoryCodes()
        : const <String>[];
    if (!context.mounted) return;
    final saved = await showCategoryFormDialog(
      context: context,
      initialCategory: category,
      existingCodes: existingCodes,
      onSave: (name, description, code, isActive) {
        if (category == null) {
          return cubit.createCategory(
            CreateCategoryParams(
              name: name,
              description: description,
              code: code,
              isActive: isActive,
            ),
          );
        }
        return cubit.updateCategory(
          UpdateCategoryParams(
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
            ? 'Categoría creada.'
            : 'Categoría actualizada.',
      );
    }
  }

  Future<void> _toggleActive(BuildContext context, Category category) async {
    final willDeactivate = category.isActive;
    final confirmed = await showAppConfirmDialog(
      context: context,
      title: willDeactivate ? 'Desactivar categoría' : 'Activar categoría',
      message: willDeactivate
          ? '¿Deseas desactivar la categoría "${category.name}"? Dejará de mostrarse para asignar nuevos productos, pero los existentes conservarán su historial.'
          : '¿Deseas reactivar la categoría "${category.name}"? Volverá a estar disponible para organizar tus productos.',
      confirmLabel: willDeactivate ? 'Desactivar' : 'Activar',
      isDestructive: willDeactivate,
    );
    if (!confirmed || !context.mounted) return;

    final error = await context.read<CatalogsCubit>().toggleCategoryActive(
      category,
    );
    if (!context.mounted) return;
    if (error != null) {
      context.showNotificationError(message: error);
    } else {
      context.showNotificationSuccess(
        message: willDeactivate
            ? 'Categoría desactivada.'
            : 'Categoría activa.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CatalogsCubit, CatalogsState>(
      builder: (context, state) {
        if (state.status == CatalogsStatus.initial ||
            state.status == CatalogsStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }
        if (state.status == CatalogsStatus.failure) {
          return GenericEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'No se pudieron cargar las categorías',
            subtitle: state.errorMessage ?? 'Ocurrió un error al consultar.',
            actionLabel: 'Reintentar',
            onAction: () => context.read<CatalogsCubit>().loadAll(),
            isError: true,
          );
        }

        final productCounts = <String, int>{};
        for (final product in state.products) {
          productCounts[product.categoryId] =
              (productCounts[product.categoryId] ?? 0) + 1;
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
            labelText: 'Buscar categoría',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          filterAnchor: AdaptiveFilterAnchor(
            activeCount: _activeFilterCount,
            sheetTitle: 'Filtrar categorías',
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
                  heroTag: 'fab_categories',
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
                sectionLabel: 'Inventario',
                title: 'Categorías',
                showServicePointPill: false,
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
                    productCounts: productCounts,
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
    required CatalogsState state,
    required List<Category> filtered,
    required Map<String, int> productCounts,
  }) {
    Widget? emptyState;
    if (state.categories.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.category_outlined,
        title: 'Aún no hay categorías',
        subtitle: 'Crea categorías como Accesorios, Bebidas, Ropa o Abarrotes para organizar tu inventario.',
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
              _buildTable(
                context: context,
                categories: filtered,
                productCounts: productCounts,
                isBusy: state.isSubmitting,
              ),
        ],
      );
    }

    Widget buildCard(BuildContext context, int index) {
      final category = filtered[index];
      return CategoryCard(
        category: category,
        productCount: productCounts[category.id] ?? 0,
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

  Widget _buildTable({
    required BuildContext context,
    required List<Category> categories,
    required Map<String, int> productCounts,
    required bool isBusy,
  }) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppDataTableCard(
      columnSpacing: AppInsets.xl,
      columns: const [
        DataColumn(label: Text('Código')),
        DataColumn(label: Text('Categoría')),
        DataColumn(label: Text('Descripción')),
        DataColumn(label: Text('Productos'), numeric: true),
        DataColumn(label: Text('Estado')),
        DataColumn(label: Text('Acciones')),
      ],
      rows: categories
          .map((category) {
            final count = productCounts[category.id] ?? 0;
            return DataRow(
              cells: [
                DataCell(
                  Text(
                    category.code,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                DataCell(
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppInsets.sm),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 280),
                      child: Wrap(
                        spacing: AppInsets.xs,
                        runSpacing: AppInsets.xs,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            category.name,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (category.isSystem)
                            CatalogMetaChip(
                              icon: Icons.lock_outline_rounded,
                              label: 'Sistema',
                              backgroundColor: colors.surfaceContainerHighest,
                              foregroundColor: colors.onSurfaceVariant,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 240),
                    child: Text(
                      category.hasDescription ? category.description! : '—',
                      style: category.hasDescription
                          ? null
                          : theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                DataCell(Text('$count')),
                DataCell(
                  CatalogStatusBadge(
                    isActive: category.isActive,
                    activeLabel: 'Activa',
                    inactiveLabel: 'Inactiva',
                  ),
                ),
                DataCell(
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!category.isSystem)
                        IconButton(
                          tooltip: 'Editar categoría',
                          icon: const Icon(Icons.edit_outlined),
                          onPressed: isBusy
                              ? null
                              : () => _openForm(context, category: category),
                        ),
                      IconButton(
                        tooltip: category.isActive
                            ? 'Desactivar categoría'
                            : 'Activar categoría',
                        icon: Icon(
                          category.isActive
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          color: category.isActive
                              ? colors.error
                              : colors.primary,
                        ),
                        onPressed: isBusy
                            ? null
                            : () => _toggleActive(context, category),
                      ),
                    ],
                  ),
                ),
              ],
            );
          })
          .toList(growable: false),
    );
  }
}

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/app_action_popover.dart';
import '../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../core/presentation/widgets/app_page_header.dart';
import '../../../../core/presentation/widgets/app_speed_dial_fab.dart';
import '../../../../core/presentation/widgets/card_grid.dart';
import '../../../../core/presentation/widgets/content_bounds.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/responsive.dart';
import '../../../people/domain/entities/person.dart';
import '../../domain/utils/product_sku_generator.dart';
import '../cubit/catalogs_cubit.dart';
import '../cubit/catalogs_state.dart';
import '../../../service_points/domain/entities/service_point.dart';
import '../../../service_points/presentation/cubit/service_points_cubit.dart';
import '../../../service_points/presentation/cubit/service_points_state.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/movement_type.dart';
import '../cubit/inventory_cubit.dart';
import '../cubit/inventory_state.dart';
import '../widgets/stock/inventory_detail_sheet.dart';
import '../widgets/stock/inventory_filter_anchor.dart';
import '../widgets/stock/inventory_product_card.dart';
import '../widgets/stock/inventory_sheet_actions.dart';
import '../widgets/stock/inventory_stock_table.dart';

/// Dashboard operativo del Punto de Servicio activo (Bodega / Venta + hojas rápidas).
class InventoryDashboardView extends StatefulWidget {
  const InventoryDashboardView({
    super.key,
    required this.onGoToServicePoints,
    required this.onGoToProducts,
    required this.onOpenReportLog,
    this.onGoToPeople,
  });

  final VoidCallback onGoToServicePoints;
  final VoidCallback onGoToProducts;
  final VoidCallback onOpenReportLog;
  final VoidCallback? onGoToPeople;

  @override
  State<InventoryDashboardView> createState() => _InventoryDashboardViewState();
}

class _InventoryDashboardViewState extends State<InventoryDashboardView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  Set<String> _selectedCategoryIds = const {};
  InventoryStockFilter _stockFilter = InventoryStockFilter.inPoint;
  String? _localPointId;
  String? _loadedPointId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _syncWithActivePoint(BuildContext context, ServicePoint? activePoint) {
    final targetId = activePoint?.id;
    if (_loadedPointId == targetId) return;
    _loadedPointId = targetId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<InventoryCubit>().loadForServicePoint(targetId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final servicePointsState = context.watch<ServicePointsCubit>().state;
    final catalogsState = context.watch<CatalogsCubit>().state;
    final effectiveId = _localPointId ?? servicePointsState.activePointId;
    final activePoint =
        servicePointsState.servicePoints
            .where((p) => p.id == effectiveId)
            .firstOrNull ??
        servicePointsState.activePoint;

    _syncWithActivePoint(context, activePoint);

    if (servicePointsState.status == ServicePointsStatus.initial ||
        servicePointsState.status == ServicePointsStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (activePoint == null) {
      return Column(
        children: [
          AppPageHeader(
            sectionLabel: 'Operación',
            title: 'Inventario',
            onManageServicePoints: widget.onGoToServicePoints,
          ),
          Expanded(
            child: ContentBounds(
              child: GenericEmptyState(
                icon: Icons.storefront_outlined,
                title: 'Selecciona o crea un punto de servicio',
                subtitle: 'Necesitas un punto de servicio activo para controlar Bodega, Venta y registrar movimientos.',
                actionLabel: 'Ir a puntos de servicio',
                onAction: widget.onGoToServicePoints,
              ),
            ),
          ),
        ],
      );
    }

    return MultiBlocListener(
      listeners: [
        BlocListener<ServicePointsCubit, ServicePointsState>(
          listenWhen: (prev, curr) => prev.activePointId != curr.activePointId,
          listener: (context, _) {
            if (_localPointId != null) {
              setState(() => _localPointId = null);
            }
          },
        ),
        BlocListener<CatalogsCubit, CatalogsState>(
          listenWhen: (prev, curr) =>
              prev.products != curr.products ||
              prev.categories != curr.categories,
          listener: (context, _) {
            context.read<InventoryCubit>().loadForServicePoint(activePoint.id);
          },
        ),
      ],
      child: BlocBuilder<InventoryCubit, InventoryState>(
        builder: (context, state) {
          if (state.status == InventoryStatus.initial ||
              state.status == InventoryStatus.loading ||
              state.servicePointId != activePoint.id) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == InventoryStatus.failure) {
            return GenericEmptyState(
              icon: Icons.error_outline_rounded,
              title: 'No se pudo cargar el inventario',
              subtitle: state.errorMessage ?? 'Ocurrió un error al consultar.',
              actionLabel: 'Reintentar',
              onAction: () => context
                  .read<InventoryCubit>()
                  .loadForServicePoint(activePoint.id),
              isError: true,
            );
          }

          final activeCategories = catalogsState.activeCategories;
          final activePeople = catalogsState.people
              .where((p) => p.isActive)
              .toList(growable: false);

          final query = _searchQuery.trim().toLowerCase();
          final hasPointItems = state.items.any((item) => item.hasPointStock);
          final filtered = state.items
              .where((item) {
                if (!InventoryFilterAnchor.matchesStockFilter(
                  item,
                  _stockFilter,
                )) {
                  return false;
                }
                if (_selectedCategoryIds.isNotEmpty &&
                    !_selectedCategoryIds.contains(item.product.categoryId)) {
                  return false;
                }
                if (query.isNotEmpty) {
                  return ProductSkuGenerator.matchesSearchTokens(query, [
                    item.product.sku,
                    item.product.name,
                    item.categoryName,
                    item.product.baseUnit,
                  ]);
                }
                return true;
              })
              .toList(growable: false);

          final compact = context.isCompact;
          final countLabel = filtered.length == 1 ? 'producto' : 'productos';
          final activeFilters = <AppActiveFilterChip>[
            if (_stockFilter != InventoryStockFilter.inPoint)
              AppActiveFilterChip(
                label: _stockFilter == InventoryStockFilter.withStock
                    ? 'Con stock'
                    : 'Todo el catálogo',
                onRemove: () =>
                    setState(() => _stockFilter = InventoryStockFilter.inPoint),
              ),
            for (final cat in activeCategories)
              if (_selectedCategoryIds.contains(cat.id))
                AppActiveFilterChip(
                  label: cat.name,
                  onRemove: () => setState(
                    () =>
                        _selectedCategoryIds = {..._selectedCategoryIds}
                          ..remove(cat.id),
                  ),
                ),
          ];
          final toolbar = AppListToolbar(
            activeFilters: activeFilters,
            onClearFilters: () => setState(() {
              _selectedCategoryIds = const {};
              _stockFilter = InventoryStockFilter.inPoint;
            }),
            searchBar: SmartSearchBar(
              controller: _searchController,
              labelText: 'Buscar por SKU, producto o categoría',
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            filterAnchor: InventoryFilterAnchor(
              activeCategories: activeCategories,
              allItems: state.items,
              stockFilter: _stockFilter,
              selectedCategoryIds: _selectedCategoryIds,
              onStockFilterChanged: (value) =>
                  setState(() => _stockFilter = value),
              onCategoriesChanged: (ids) =>
                  setState(() => _selectedCategoryIds = ids),
              onClearAll: () => setState(() {
                _selectedCategoryIds = const {};
                _stockFilter = InventoryStockFilter.inPoint;
              }),
            ),
          );

          final canQuickOperate =
              activePoint.isActive &&
              state.items.isNotEmpty &&
              !state.isSubmitting;
          void openDirect(MovementType type) => runInventoryDirectOperation(
            context: context,
            servicePointId: activePoint.id,
            items: state.items,
            activePeople: activePeople,
            type: type,
            onGoToPeople: widget.onGoToPeople,
          );

          return Scaffold(
            backgroundColor: Theme.of(context).scaffoldBackgroundColor,
            floatingActionButton: compact && canQuickOperate
                ? AppSpeedDialFab(
                    heroTag: 'fab_inventory_ops',
                    openTooltip: 'Comprar o surtir',
                    resetKey: activePoint.id,
                    actions: [
                      AppSpeedDialAction(
                        icon: Icons.add_shopping_cart_rounded,
                        label: 'Comprar',
                        onTap: () => openDirect(MovementType.purchase),
                      ),
                      AppSpeedDialAction(
                        icon: Icons.swap_horiz_rounded,
                        label: 'Surtir a Venta',
                        onTap: () => openDirect(MovementType.transferToSales),
                      ),
                    ],
                  )
                : null,
            body: Column(
              children: [
                AppPageHeader(
                  sectionLabel: 'Operación',
                  title: 'Inventario',
                  showServicePointPill: true,
                  selectedServicePointId: activePoint.id,
                  onServicePointSelected: (id) {
                    if (id == activePoint.id) return;
                    setState(() {
                      _localPointId = id;
                      _loadedPointId = id;
                    });
                    context.read<InventoryCubit>().loadForServicePoint(id);
                  },
                  subtitle: '${filtered.length} $countLabel',
                  onManageServicePoints: widget.onGoToServicePoints,
                  trailing: compact
                      ? AppActionPopover(
                          headerLabel: 'Acciones',
                          actions: [
                            AppPopoverAction(
                              icon: Icons.assessment_outlined,
                              title: 'Ver reporte',
                              onTap: widget.onOpenReportLog,
                            ),
                          ],
                          triggerBuilder: (context, controller) => IconButton(
                            tooltip: 'Más opciones',
                            icon: const Icon(Icons.more_vert_rounded),
                            onPressed: () => controller.isOpen
                                ? controller.close()
                                : controller.open(),
                          ),
                        )
                      : null,
                  actions: [
                    if (!compact)
                      OutlinedButton(
                        onPressed: widget.onOpenReportLog,
                        child: const Text('Reporte'),
                      ),
                    if (!compact && canQuickOperate) ...[
                      OutlinedButton(
                        onPressed: () =>
                            openDirect(MovementType.transferToSales),
                        child: const Text('Surtir'),
                      ),
                      FilledButton(
                        onPressed: () => openDirect(MovementType.purchase),
                        child: const Text('Comprar'),
                      ),
                    ],
                  ],
                ),
                Expanded(
                  child: ContentBounds(
                    child: _buildBody(
                      context,
                      toolbar,
                      activePoint,
                      state,
                      filtered,
                      activePeople,
                      hasPointItems,
                      query.isNotEmpty || _selectedCategoryIds.isNotEmpty,
                      openDirect,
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

  Widget _buildBody(
    BuildContext context,
    Widget toolbar,
    ServicePoint activePoint,
    InventoryState state,
    List<InventoryItem> filtered,
    List<Person> activePeople,
    bool hasPointItems,
    bool hasSearchOrCategoryFilter,
    ValueChanged<MovementType> openDirect,
  ) {
    Widget? emptyState;
    if (state.items.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.inventory_2_outlined,
        title: 'Aún no hay productos en catálogo',
        subtitle: 'Da de alta tus productos primero para poder comprar, surtir y vender en este punto.',
        actionLabel: 'Ir a productos',
        onAction: widget.onGoToProducts,
      );
    } else if (!hasPointItems &&
        _stockFilter == InventoryStockFilter.inPoint &&
        !hasSearchOrCategoryFilter) {
      emptyState = GenericEmptyState(
        icon: Icons.add_shopping_cart_rounded,
        title: 'Sin existencias en ${activePoint.name}',
        subtitle: 'Los productos aparecen aquí al registrar su primera compra en este punto.',
        actionLabel: activePoint.isActive ? 'Registrar compra' : null,
        onAction: activePoint.isActive
            ? () => openDirect(MovementType.purchase)
            : null,
      );
    } else if (filtered.isEmpty) {
      emptyState = GenericEmptyState(
        icon: Icons.search_off_rounded,
        title: 'Sin resultados',
        subtitle: 'Ningún producto coincide con la búsqueda o filtros activos.',
        actionLabel: 'Limpiar filtros',
        onAction: () {
          _searchController.clear();
          setState(() {
            _searchQuery = '';
            _selectedCategoryIds = const {};
            _stockFilter = InventoryStockFilter.inPoint;
          });
        },
      );
    }

    void onQuickMovement(InventoryItem item, MovementType type) =>
        runInventoryQuickMovement(
          context: context,
          servicePointId: activePoint.id,
          item: item,
          type: type,
          activePeople: activePeople,
          onGoToPeople: widget.onGoToPeople,
        );

    void openDetail(InventoryItem item) => showInventoryDetailSheet(
      context: context,
      item: item,
      canOperate: activePoint.isActive,
      onQuickMovement: (type, variant) => runInventoryQuickMovement(
        context: context,
        servicePointId: activePoint.id,
        item: item,
        type: type,
        activePeople: activePeople,
        initialVariant: variant,
        onGoToPeople: widget.onGoToPeople,
      ),
      onAllocateToVariant: (target) => runAllocateGeneralToVariant(
        context: context,
        servicePointId: activePoint.id,
        item: item,
        initialTargetVariant: target,
      ),
      onToggleTrackStockByVariant: (enabled) => runToggleTrackStockByVariant(
        context: context,
        servicePointId: activePoint.id,
        productId: item.product.id,
        enabled: enabled,
      ),
      onConsolidateToGeneral: () => runConsolidateVariantsToGeneral(
        context: context,
        servicePointId: activePoint.id,
        productId: item.product.id,
      ),
    );

    if (!context.isCompact) {
      return ListView(
        children: [
          toolbar,
          const SizedBox(height: AppInsets.md),
          emptyState ??
              InventoryStockTable(
                items: filtered,
                canOperate: activePoint.isActive,
                isBusy: state.isSubmitting,
                onSelectItem: openDetail,
                onQuickMovement: onQuickMovement,
                onAllocateToVariant: (item) => runAllocateGeneralToVariant(
                  context: context,
                  servicePointId: activePoint.id,
                  item: item,
                ),
              ),
        ],
      );
    }

    Widget buildCard(BuildContext context, int index) {
      final item = filtered[index];
      return InventoryProductCard(
        item: item,
        canOperate: activePoint.isActive,
        isBusy: state.isSubmitting,
        onTap: () => openDetail(item),
        onQuickMovement: (type) => onQuickMovement(item, type),
        onAllocateToVariant: () => runAllocateGeneralToVariant(
          context: context,
          servicePointId: activePoint.id,
          item: item,
        ),
      );
    }

    return CardGrid(
      header: toolbar,
      itemCount: emptyState != null ? 0 : filtered.length,
      emptyState: emptyState,
      horizontalCard: buildCard,
      verticalCard: buildCard,
    );
  }
}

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
import '../../../catalogs/domain/entities/person.dart';
import '../../../catalogs/domain/utils/product_sku_generator.dart';
import '../../../catalogs/presentation/cubit/catalogs_cubit.dart';
import '../../../catalogs/presentation/cubit/catalogs_state.dart';
import '../../../service_points/domain/entities/service_point.dart';
import '../../../service_points/presentation/cubit/service_points_cubit.dart';
import '../../../service_points/presentation/cubit/service_points_state.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/movement_type.dart';
import '../cubit/inventory_cubit.dart';
import '../cubit/inventory_state.dart';
import '../widgets/inventory_filter_anchor.dart';
import '../widgets/inventory_product_card.dart';
import '../widgets/inventory_stock_table.dart';
import '../widgets/movement_bottom_sheet.dart';
import '../widgets/physical_count_sheet.dart';
import '../widgets/quick_sale_sheet.dart';

/// Dashboard operativo del Punto de Servicio activo (Bodega / Venta + hojas rápidas).
class InventoryDashboardView extends StatefulWidget {
  const InventoryDashboardView({
    super.key,
    required this.onGoToServicePoints,
    required this.onGoToProducts,
    required this.onOpenReportLog,
  });

  final VoidCallback onGoToServicePoints;
  final VoidCallback onGoToProducts;
  final VoidCallback onOpenReportLog;

  @override
  State<InventoryDashboardView> createState() => _InventoryDashboardViewState();
}

class _InventoryDashboardViewState extends State<InventoryDashboardView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  Set<int> _selectedCategoryIds = const {};
  InventoryStockFilter _stockFilter = InventoryStockFilter.inPoint;
  int? _localPointId;
  int? _loadedPointId;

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

  Future<void> _openDirectOperation(
    BuildContext context, {
    required int servicePointId,
    required List<InventoryItem> items,
    required List<Person> activePeople,
    required MovementType type,
  }) async {
    final cubit = context.read<InventoryCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showQuickSaleSheet(
      context: context,
      servicePointId: servicePointId,
      items: items,
      people: activePeople,
      type: type,
      onSubmit: cubit.registerMovement,
    );
    if (saved == true && mounted) {
      final msg = type == MovementType.purchase
          ? 'Compra registrada.'
          : 'Surtido a Venta registrado.';
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _openQuickMovement(
    BuildContext context, {
    required int servicePointId,
    required InventoryItem item,
    required MovementType type,
    required List<Person> activePeople,
  }) async {
    final cubit = context.read<InventoryCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final saved = await showMovementBottomSheet(
      context: context,
      servicePointId: servicePointId,
      item: item,
      type: type,
      people: activePeople,
      onSubmit: cubit.registerMovement,
    );
    if (saved == true && mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Movimiento registrado.')),
      );
    }
  }

  Future<void> _openPhysicalCount(
    BuildContext context,
    int servicePointId,
    InventoryItem item,
  ) async {
    final cubit = context.read<InventoryCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final adjusted = await showPhysicalCountBottomSheet(
      context: context,
      servicePointId: servicePointId,
      item: item,
      onSubmit: cubit.registerPhysicalCount,
    );
    if (adjusted != null && mounted) {
      final msg = adjusted
          ? 'Conteo aplicado y stock ajustado.'
          : 'El conteo cuadra exacto con el sistema.';
      messenger.showSnackBar(SnackBar(content: Text(msg)));
    }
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
          final toolbar = AppListToolbar(
            count: filtered.length,
            countLabel: countLabel,
            subtitle: 'En ${activePoint.name}',
            showCounter: !compact,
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
          void openDirect(MovementType type) => _openDirectOperation(
            context,
            servicePointId: activePoint.id,
            items: state.items,
            activePeople: activePeople,
            type: type,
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
                  subtitle: compact
                      ? '${activePoint.name} · ${filtered.length} $countLabel'
                      : null,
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
                      OutlinedButton.icon(
                        onPressed: widget.onOpenReportLog,
                        icon: const Icon(Icons.assessment_outlined, size: 18),
                        label: const Text('Ver reporte'),
                      ),
                    if (!compact && canQuickOperate) ...[
                      OutlinedButton.icon(
                        onPressed: () =>
                            openDirect(MovementType.transferToSales),
                        icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                        label: const Text('Surtir'),
                      ),
                      FilledButton.icon(
                        onPressed: () => openDirect(MovementType.purchase),
                        icon: const Icon(
                          Icons.add_shopping_cart_rounded,
                          size: 18,
                        ),
                        label: const Text('Comprar'),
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
        subtitle: 'Los insumos aparecen aquí al registrar su primera compra en este punto.',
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
        _openQuickMovement(
          context,
          servicePointId: activePoint.id,
          item: item,
          type: type,
          activePeople: activePeople,
        );
    void onPhysicalCount(InventoryItem item) =>
        _openPhysicalCount(context, activePoint.id, item);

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
                onQuickMovement: onQuickMovement,
                onPhysicalCount: onPhysicalCount,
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
        onQuickMovement: (type) => onQuickMovement(item, type),
        onPhysicalCount: () => onPhysicalCount(item),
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

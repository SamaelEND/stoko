import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../core/presentation/widgets/app_page_header.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../core/utils/extensions/notification_utils.dart';
import '../../../../core/utils/responsive.dart';
import '../../../people/domain/entities/person.dart';
import '../../../inventory/presentation/cubit/catalogs_cubit.dart';
import '../../../reports/presentation/cubit/reports_cubit.dart';
import '../../../reports/presentation/cubit/reports_state.dart';
import '../../../service_points/domain/entities/service_point.dart';
import '../../../service_points/presentation/cubit/service_points_cubit.dart';
import '../../../service_points/presentation/cubit/service_points_state.dart';
import '../../../inventory/domain/entities/inventory_item.dart';
import '../../../inventory/domain/entities/movement_type.dart';
import '../../../inventory/presentation/cubit/inventory_cubit.dart';
import '../../../inventory/presentation/cubit/inventory_state.dart';
import '../cubit/sale_cart_cubit.dart';
import '../widgets/cart/sale_cart_panel.dart';
import '../widgets/cart/sale_cart_sheet.dart';
import '../widgets/cart/sale_cart_summary_bar.dart';
import '../widgets/catalog/sales_catalog_filter.dart';
import '../widgets/catalog/sales_catalog_pane.dart';
import '../widgets/cart/sales_checkout_flow.dart';
import '../widgets/sales_filter_anchor.dart';
import '../widgets/sales_header_actions.dart';
import '../widgets/quick_operations/sales_quick_operations.dart';
import '../widgets/sessions/sales_session_flows.dart';
import '../widgets/sessions/work_session_controls.dart';

/// Punto de venta del turno activo: catálogo de tarjetas vendibles + carrito
/// (panel lateral en escritorio/tablet, barra y bottom sheet en móvil).
class SalesView extends StatefulWidget {
  const SalesView({
    super.key,
    required this.onGoToServicePoints,
    required this.onGoToCatalog,
    this.onGoToInventory,
    this.onOpenSalesHistory,
    this.onGoToPeople,
  });

  final VoidCallback onGoToServicePoints;
  final VoidCallback onGoToCatalog;
  final VoidCallback? onGoToInventory;
  final VoidCallback? onOpenSalesHistory;
  final VoidCallback? onGoToPeople;

  @override
  State<SalesView> createState() => _SalesViewState();
}

class _SalesViewState extends State<SalesView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  Set<String> _selectedCategoryIds = const {};
  String? _loadedPointId;
  bool _isCheckingOut = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount => _selectedCategoryIds.isNotEmpty ? 1 : 0;

  void _syncWithActivePoint(String? targetId) {
    if (_loadedPointId == targetId) return;
    _loadedPointId = targetId;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<InventoryCubit>().loadForServicePoint(targetId);
      context.read<ReportsCubit>().loadForServicePoint(targetId);
      context.read<SaleCartCubit>().bindServicePoint(targetId);
    });
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _selectedCategoryIds = const {};
    });
  }

  void _incrementLine(String lineKey) {
    final error = context.read<SaleCartCubit>().incrementKey(lineKey);
    if (error != null) context.showNotificationError(message: error);
  }

  void _decrementLine(String lineKey) {
    final error = context.read<SaleCartCubit>().decrementKey(lineKey);
    if (error != null) context.showNotificationError(message: error);
  }

  void _runQuickOperation({
    required ServicePoint activePoint,
    required List<InventoryItem> items,
    required List<Person> people,
    required MovementType type,
  }) {
    runSalesQuickOperation(
      context: context,
      inventoryCubit: context.read<InventoryCubit>(),
      activePoint: activePoint,
      items: items,
      people: people,
      type: type,
      onGoToPeople: widget.onGoToPeople,
    );
  }

  Future<void> _handleCheckout({
    required ServicePoint activePoint,
    required bool hasOpenSession,
    required List<Person> activePeople,
    required VoidCallback? onStartSession,
  }) async {
    if (_isCheckingOut) return;
    final cartCubit = context.read<SaleCartCubit>();
    final cart = cartCubit.state;
    if (cart.isEmpty) return;
    if (!hasOpenSession) {
      onStartSession?.call();
      return;
    }
    final invCubit = context.read<InventoryCubit>();
    if (invCubit.state.servicePointId != activePoint.id) return;

    final personName =
        activePeople
            .where((person) => person.id == cart.personId)
            .firstOrNull
            ?.displayName ??
        'Cliente general';
    try {
      final registered = await runSaleCheckoutFlow(
        context: context,
        cart: cart,
        customerName: personName,
        onRegister: () {
          if (mounted) setState(() => _isCheckingOut = true);
          return invCubit.registerSale(
            buildRegisterSaleRequest(
              servicePointId: activePoint.id,
              cart: cart,
            ),
          );
        },
      );
      if (!mounted) return;
      if (registered) {
        cartCubit.clear();
        context.showNotificationSuccess(
          message: 'Venta registrada correctamente.',
        );
      }
    } finally {
      if (mounted && _isCheckingOut) {
        setState(() => _isCheckingOut = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final spState = context.watch<ServicePointsCubit>().state;
    final catalogsState = context.watch<CatalogsCubit>().state;
    final invState = context.watch<InventoryCubit>().state;
    final cartState = context.watch<SaleCartCubit>().state;
    final activePoint = spState.activePoint;

    _syncWithActivePoint(activePoint?.id);

    if (spState.status == ServicePointsStatus.initial ||
        spState.status == ServicePointsStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (activePoint == null) {
      return SalesNoActivePointScaffold(
        onGoToServicePoints: widget.onGoToServicePoints,
      );
    }

    final activePeople = catalogsState.people
        .where((person) => person.isActive)
        .toList(growable: false);
    final attendingPeople = activePeople
        .where((person) => person.canAttend)
        .toList(growable: false);
    final activeCategories = catalogsState.activeCategories;
    final isInventorySynced = invState.servicePointId == activePoint.id;
    final canOperate =
        activePoint.isActive &&
        isInventorySynced &&
        invState.items.isNotEmpty &&
        !invState.isSubmitting;
    final compact = context.isCompact;
    final reportsState = context.watch<ReportsCubit>().state;
    final hasSyncedReports = reportsState.servicePointId == activePoint.id;
    final openSession = hasSyncedReports ? reportsState.openWorkSession : null;
    final openShift = hasSyncedReports ? reportsState.openWorkShift : null;
    final hasOpenSession = openSession != null;
    final isFirstShift =
        !hasSyncedReports || reportsState.isFirstShiftInOpenSession;
    final activeOperatorName = openShift?.personId == null
        ? null
        : catalogsState.people
              .where((person) => person.id == openShift!.personId)
              .firstOrNull
              ?.displayName;
    // Solo se ofertan productos activos con existencia en Venta.
    final sellableItems = isInventorySynced
        ? sellableItemsFor(invState.items)
        : const <InventoryItem>[];
    final countByCategory = countSellableByCategory(sellableItems);
    final filtered = filterSellableItems(
      sellableItems,
      query: _searchQuery,
      categoryIds: _selectedCategoryIds,
    );
    final entries = expandSellableEntries(filtered, query: _searchQuery);
    final countText =
        '${entries.length} ${entries.length == 1 ? 'producto' : 'productos'}';
    final sessionHeaderText = openSession != null
        ? formatActiveSessionHeaderText(
            openSession,
            activeShift: openShift,
            activeOperatorName: activeOperatorName,
            isFirstShift: isFirstShift,
            timezoneId: activePoint.timezone,
          )
        : null;
    final headerSubtitle = !isInventorySynced
        ? null
        : (compact && sessionHeaderText != null
              ? '$countText · $sessionHeaderText'
              : countText);

    final onCustomerReturn = canOperate
        ? () => _runQuickOperation(
            activePoint: activePoint,
            items: invState.items,
            people: activePeople,
            type: MovementType.customerReturn,
          )
        : null;
    final onInternalUse = canOperate
        ? () => _runQuickOperation(
            activePoint: activePoint,
            items: invState.items,
            people: activePeople,
            type: MovementType.internalUse,
          )
        : null;
    final sessions = buildSalesSessionFlows(
      context: context,
      activePoint: activePoint,
      attendingPeople: attendingPeople,
      openSession: openSession,
      openShift: openShift,
      activeOperatorName: activeOperatorName,
      hasSyncedReports: hasSyncedReports,
      hasItems: invState.items.isNotEmpty,
      onGoToPeople: widget.onGoToPeople,
    );
    final onOpenSession = sessions.onOpenSession;
    final onSwitchShift = sessions.onSwitchShift;
    final onCloseSession = sessions.onCloseSession;

    Future<void> openCartSheet() => showSaleCartSheet(
      context: context,
      cubit: context.read<SaleCartCubit>(),
      people: activePeople,
      hasOpenSession: hasOpenSession,
      isSubmitting: _isCheckingOut,
      onCheckout: () => _handleCheckout(
        activePoint: activePoint,
        hasOpenSession: hasOpenSession,
        activePeople: activePeople,
        onStartSession: onOpenSession,
      ),
      onStartSession: onOpenSession,
    );

    return BlocListener<InventoryCubit, InventoryState>(
      listenWhen: (prev, curr) =>
          prev.recentMovements != curr.recentMovements ||
          prev.items != curr.items,
      listener: (context, state) {
        context.read<ReportsCubit>().loadForServicePoint(activePoint.id);
        context.read<SaleCartCubit>().syncInventory(
          state.items,
          servicePointId: activePoint.id,
        );
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        bottomNavigationBar: compact && cartState.hasItems
            ? SaleCartSummaryBar(state: cartState, onTap: openCartSheet)
            : null,
        body: Column(
          children: [
            AppPageHeader(
              sectionLabel: 'Operación',
              title: 'Ventas',
              showServicePointPill: true,
              selectedServicePointId: activePoint.id,
              titleBadges: [
                if (!compact && openSession != null)
                  WorkSessionStatusChip(
                    session: openSession,
                    activeShift: openShift,
                    activeOperatorName: activeOperatorName,
                    isFirstShift: isFirstShift,
                    timezoneId: activePoint.timezone,
                  ),
              ],
              subtitle: headerSubtitle,
              trailing: compact
                  ? buildSalesMobileOverflowMenu(
                      onCustomerReturn: onCustomerReturn,
                      onInternalUse: onInternalUse,
                      onOpenSalesHistory: widget.onOpenSalesHistory,
                      onSwitchShift: onSwitchShift,
                      onCloseSession: onCloseSession,
                    )
                  : null,
              onManageServicePoints: widget.onGoToServicePoints,
              actions: compact
                  ? const []
                  : buildSalesDesktopHeaderActions(
                      onCustomerReturn: onCustomerReturn,
                      onInternalUse: onInternalUse,
                      onOpenSalesHistory: widget.onOpenSalesHistory,
                      onSwitchShift: onSwitchShift,
                      onCloseSession: onCloseSession,
                    ),
            ),
            Expanded(
              child: BlocBuilder<ReportsCubit, ReportsState>(
                builder: (context, currentReports) {
                  if (invState.status == InventoryStatus.failure) {
                    return GenericEmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'No se pudo cargar el inventario',
                      subtitle:
                          invState.errorMessage ??
                          'Ocurrió un error al consultar.',
                      actionLabel: 'Reintentar',
                      onAction: () => context
                          .read<InventoryCubit>()
                          .loadForServicePoint(activePoint.id),
                      isError: true,
                    );
                  }
                  if (currentReports.status == ReportsStatus.initial ||
                      currentReports.status == ReportsStatus.loading ||
                      currentReports.servicePointId != activePoint.id ||
                      !isInventorySynced) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (currentReports.status == ReportsStatus.failure) {
                    return GenericEmptyState(
                      icon: Icons.error_outline_rounded,
                      title: 'No se pudieron cargar las ventas',
                      subtitle:
                          currentReports.errorMessage ??
                          'Ocurrió un error al consultar.',
                      actionLabel: 'Reintentar',
                      onAction: () => context
                          .read<ReportsCubit>()
                          .loadForServicePoint(activePoint.id),
                      isError: true,
                    );
                  }

                  final horizontalPad = context.pagePadding;
                  final activeFilters = [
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
                    onClearFilters: () =>
                        setState(() => _selectedCategoryIds = const {}),
                    searchBar: SmartSearchBar(
                      controller: _searchController,
                      labelText: 'Buscar producto por SKU, nombre o categoría',
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                    ),
                    filterAnchor: SalesFilterAnchor(
                      activeCount: _activeFilterCount,
                      selectedCategoryIds: _selectedCategoryIds,
                      activeCategories: activeCategories,
                      countByCategory: countByCategory,
                      filteredCount: filtered.length,
                      totalCount: sellableItems.length,
                      onCategoriesChanged: (ids) =>
                          setState(() => _selectedCategoryIds = ids),
                      onClearAll: () =>
                          setState(() => _selectedCategoryIds = const {}),
                    ),
                  );

                  final catalogPane = SalesCatalogPane(
                    toolbar: toolbar,
                    allItems: invState.items,
                    sellableItems: sellableItems,
                    entries: entries,
                    hasOpenSession: hasOpenSession,
                    onOpenSession: onOpenSession,
                    onGoToCatalog: widget.onGoToCatalog,
                    onGoToInventory: widget.onGoToInventory,
                    onClearFilters: _clearFilters,
                    cartQuantityFor: (entry) => cartState.quantityInCartFor(
                      entry.item.product.id,
                      variantId: entry.variant?.id,
                    ),
                    onAddPressed: (entry) => runAddToCartFlow(
                      context: context,
                      cartCubit: context.read<SaleCartCubit>(),
                      entry: entry,
                      optionalAttributes: catalogsState.activeVariantAttributes,
                    ),
                    horizontalPadding: horizontalPad,
                  );

                  return LayoutBuilder(
                    builder: (context, constraints) {
                      final showPanel = !compact && cartState.hasItems;
                      if (!showPanel) return catalogPane;
                      final panelWidth = constraints.maxWidth >= 1100
                          ? 380.0
                          : constraints.maxWidth >= 840
                          ? 340.0
                          : 300.0;
                      return Row(
                        children: [
                          Expanded(child: catalogPane),
                          const VerticalDivider(width: 1),
                          SizedBox(
                            width: panelWidth,
                            child: SaleCartPanel(
                              state: cartState,
                              people: activePeople,
                              enabled: !_isCheckingOut,
                              isSubmitting:
                                  _isCheckingOut || invState.isSubmitting,
                              hasOpenSession: hasOpenSession,
                              onCheckout: () => _handleCheckout(
                                activePoint: activePoint,
                                hasOpenSession: hasOpenSession,
                                activePeople: activePeople,
                                onStartSession: onOpenSession,
                              ),
                              onStartSession: onOpenSession,
                              onClear: () =>
                                  context.read<SaleCartCubit>().clear(),
                              onPersonSelected: (id) => context
                                  .read<SaleCartCubit>()
                                  .selectPerson(id),
                              onIncrement: _incrementLine,
                              onDecrement: _decrementLine,
                              onRemove: (key) => context
                                  .read<SaleCartCubit>()
                                  .removeLineKey(key),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

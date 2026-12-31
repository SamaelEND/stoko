import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../core/presentation/widgets/app_page_header.dart';
import '../../../../core/presentation/widgets/app_speed_dial_fab.dart';
import '../../../../core/presentation/widgets/content_bounds.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/value_objects/money.dart';
import '../../../catalogs/domain/entities/person.dart';
import '../../../catalogs/domain/utils/product_sku_generator.dart';
import '../../../catalogs/presentation/cubit/catalogs_cubit.dart';
import '../../../reports/domain/entities/movement_log_entry.dart';
import '../../../reports/presentation/cubit/reports_cubit.dart';
import '../../../reports/presentation/cubit/reports_state.dart';
import '../../../service_points/domain/entities/service_point.dart';
import '../../../service_points/presentation/cubit/service_points_cubit.dart';
import '../../../service_points/presentation/cubit/service_points_state.dart';
import '../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../domain/entities/inventory_item.dart';
import '../../domain/entities/movement_type.dart';
import '../cubit/inventory_cubit.dart';
import '../cubit/inventory_state.dart';
import '../widgets/quick_sale_sheet.dart';
import '../widgets/sale_row_card.dart';
import '../widgets/sales_list_section.dart';
import '../widgets/void_sale_dialog.dart';
import '../widgets/work_session_controls.dart';

/// Sección dedicada de Ventas: permite registrar ventas / uso interno mediante
/// selector buscable de producto y lista debajo todas las ventas registradas.
class SalesView extends StatefulWidget {
  const SalesView({
    super.key,
    required this.onGoToServicePoints,
    required this.onGoToCatalog,
  });

  final VoidCallback onGoToServicePoints;
  final VoidCallback onGoToCatalog;

  @override
  State<SalesView> createState() => _SalesViewState();
}

class _SalesViewState extends State<SalesView> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  Set<int> _selectedCategoryIds = const {};
  bool _includeVoided = false;

  /// `null` muestra por defecto únicamente las ventas de la sesión actual.
  WorkSessionFilter? _manualSessionFilter;
  bool _showSalesList = false;
  int? _loadedPointId;

  @override
  void initState() {
    super.initState();
    loadShowSalesListPreference().then((saved) {
      if (mounted && saved != _showSalesList) {
        setState(() => _showSalesList = saved);
      }
    });
  }

  Future<void> _setShowSalesList(bool visible) async {
    if (_showSalesList != visible) {
      setState(() => _showSalesList = visible);
    }
    await saveShowSalesListPreference(visible);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount =>
      (_selectedCategoryIds.isNotEmpty ? 1 : 0) +
      (_includeVoided ? 1 : 0) +
      (_manualSessionFilter != null ? 1 : 0);

  void _syncWithActivePoint(BuildContext context, int? targetId) {
    if (_loadedPointId == targetId) return;
    _loadedPointId = targetId;
    _manualSessionFilter = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<InventoryCubit>().loadForServicePoint(targetId);
      context.read<ReportsCubit>().loadForServicePoint(targetId);
    });
  }

  Future<void> _openQuickOperation(
    BuildContext context, {
    required ServicePoint activePoint,
    required List<InventoryItem> items,
    required List<Person> people,
    required MovementType type,
  }) async {
    final invCubit = context.read<InventoryCubit>();
    final reportsCubit = context.read<ReportsCubit>();
    final messenger = ScaffoldMessenger.of(context);

    final saved = await showQuickSaleSheet(
      context: context,
      servicePointId: activePoint.id,
      items: items,
      people: people,
      type: type,
      onSubmit: invCubit.registerMovement,
    );
    if (saved == true && mounted) {
      await reportsCubit.loadForServicePoint(activePoint.id);
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            type == MovementType.sale
                ? 'Venta registrada correctamente.'
                : 'Uso interno registrado.',
          ),
        ),
      );
    }
  }

  Future<void> _voidSale(
    BuildContext context,
    ServicePoint activePoint,
    MovementLogEntry entry,
  ) async {
    final invCubit = context.read<InventoryCubit>();
    final reportsCubit = context.read<ReportsCubit>();
    final messenger = ScaffoldMessenger.of(context);
    final payload = await showVoidSaleReasonDialog(context, entry);
    if (payload == null || !mounted) return;
    final isPartial = payload.quantity.compareTo(entry.movement.quantity) < 0;
    final error = await invCubit.voidMovement(
      entry.movement.id,
      reason: payload.reason,
      quantity: payload.quantity,
    );
    if (!mounted) return;
    if (error == null) {
      await reportsCubit.loadForServicePoint(activePoint.id);
    }
    if (!mounted) return;
    final successMsg = isPartial
        ? 'Anulación parcial aplicada y stock revertido.'
        : 'Venta anulada y stock revertido.';
    messenger.showSnackBar(SnackBar(content: Text(error ?? successMsg)));
  }

  @override
  Widget build(BuildContext context) {
    final spState = context.watch<ServicePointsCubit>().state;
    final catalogsState = context.watch<CatalogsCubit>().state;
    final invState = context.watch<InventoryCubit>().state;
    final activePoint = spState.activePoint;

    _syncWithActivePoint(context, activePoint?.id);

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
        .where((p) => p.isActive)
        .toList(growable: false);
    final activeCategories = catalogsState.activeCategories;
    final canSell =
        activePoint.isActive &&
        invState.servicePointId == activePoint.id &&
        invState.items.isNotEmpty &&
        !invState.isSubmitting;

    final compact = context.isCompact;
    final reportsState = context.watch<ReportsCubit>().state;
    final hasSyncedReports = reportsState.servicePointId == activePoint.id;
    final openSession = hasSyncedReports ? reportsState.openWorkSession : null;
    final mobileSalesCount = hasSyncedReports
        ? reportsState.movementLog.where((e) {
            if (e.movement.type != MovementType.sale) return false;
            if (!_includeVoided && e.movement.isVoided) return false;
            if (_manualSessionFilter != null) {
              return _manualSessionFilter!.matches(e.movement.sessionId);
            }
            return openSession != null &&
                e.movement.sessionId == openSession.id;
          }).length
        : 0;
    final mobileCountLabel = mobileSalesCount == 1 ? 'venta' : 'ventas';
    final mobileSubtitle = openSession != null
        ? formatActiveSessionHeaderText(
            openSession,
            timezoneId: activePoint.timezone,
          )
        : '$mobileSalesCount $mobileCountLabel';

    final onNewSale = canSell
        ? () => _openQuickOperation(
            context,
            activePoint: activePoint,
            items: invState.items,
            people: activePeople,
            type: MovementType.sale,
          )
        : null;
    final onInternalUse = canSell
        ? () => _openQuickOperation(
            context,
            activePoint: activePoint,
            items: invState.items,
            people: activePeople,
            type: MovementType.internalUse,
          )
        : null;

    final onHideSales = _showSalesList && invState.items.isNotEmpty
        ? () => _setShowSalesList(false)
        : null;

    final onOpenSession =
        activePoint.isActive &&
            invState.items.isNotEmpty &&
            hasSyncedReports &&
            openSession == null
        ? () => runOpenWorkSessionFlow(
            context: context,
            servicePointName: activePoint.name,
            timezoneId: activePoint.timezone,
            onSubmit: ({description, required openedAt}) =>
                context.read<ReportsCubit>().openWorkSession(
                  servicePointId: activePoint.id,
                  description: description,
                  openedAt: openedAt,
                ),
          )
        : null;

    final onCloseSession = activePoint.isActive && openSession != null
        ? () => runCloseWorkSessionFlow(
            context: context,
            session: openSession,
            timezoneId: activePoint.timezone,
            onConfirmClose: () => context.read<ReportsCubit>().closeWorkSession(
              servicePointId: activePoint.id,
              sessionId: openSession.id,
            ),
          )
        : null;

    return BlocListener<InventoryCubit, InventoryState>(
      listenWhen: (prev, curr) =>
          prev.recentMovements != curr.recentMovements ||
          prev.items != curr.items,
      listener: (context, _) {
        context.read<ReportsCubit>().loadForServicePoint(activePoint.id);
      },
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        floatingActionButton: compact && canSell
            ? AppSpeedDialFab(
                heroTag: 'fab_sales_ops',
                resetKey: activePoint.id,
                actions: [
                  AppSpeedDialAction(
                    icon: Icons.add_shopping_cart_rounded,
                    label: 'Nueva venta',
                    onTap: onNewSale!,
                  ),
                ],
              )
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
                    timezoneId: activePoint.timezone,
                  ),
              ],
              subtitle: compact ? mobileSubtitle : null,
              trailing: compact
                  ? buildSalesMobileOverflowMenu(
                      onNewSale: onNewSale,
                      onInternalUse: onInternalUse,
                      onHideSales: onHideSales,
                      onCloseSession: onCloseSession,
                    )
                  : null,
              onManageServicePoints: widget.onGoToServicePoints,
              actions: compact
                  ? const []
                  : buildSalesDesktopHeaderActions(
                      onNewSale: onNewSale,
                      onInternalUse: onInternalUse,
                      onHideSales: onHideSales,
                      onCloseSession: onCloseSession,
                    ),
            ),
            Expanded(
              child: BlocBuilder<ReportsCubit, ReportsState>(
                builder: (context, reportsState) {
                  if (reportsState.status == ReportsStatus.initial ||
                      reportsState.status == ReportsStatus.loading ||
                      reportsState.servicePointId != activePoint.id ||
                      invState.servicePointId != activePoint.id) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (reportsState.status == ReportsStatus.failure) {
                    return ContentBounds(
                      child: GenericEmptyState(
                        icon: Icons.error_outline_rounded,
                        title: 'No se pudieron cargar las ventas',
                        subtitle:
                            reportsState.errorMessage ??
                            'Ocurrió un error al consultar.',
                        actionLabel: 'Reintentar',
                        onAction: () => context
                            .read<ReportsCubit>()
                            .loadForServicePoint(activePoint.id),
                        isError: true,
                      ),
                    );
                  }

                  final allSales = reportsState.movementLog
                      .where((e) => e.movement.type == MovementType.sale)
                      .toList(growable: false);

                  // Por defecto, solo se muestran las ventas de la sesión actual.
                  final scopeSales = allSales
                      .where((entry) {
                        if (_manualSessionFilter != null) {
                          return _manualSessionFilter!.matches(
                            entry.movement.sessionId,
                          );
                        }
                        return openSession != null &&
                            entry.movement.sessionId == openSession.id;
                      })
                      .toList(growable: false);

                  final countByCategory = <int, int>{};
                  for (final entry in scopeSales) {
                    if (!_includeVoided && entry.movement.isVoided) continue;
                    countByCategory[entry.product.categoryId] =
                        (countByCategory[entry.product.categoryId] ?? 0) + 1;
                  }

                  final countBySessionId = <int, int>{};
                  var withoutSessionCount = 0;
                  for (final entry in allSales) {
                    if (!_includeVoided && entry.movement.isVoided) continue;
                    final sid = entry.movement.sessionId;
                    if (sid == null) {
                      withoutSessionCount++;
                    } else {
                      countBySessionId[sid] = (countBySessionId[sid] ?? 0) + 1;
                    }
                  }

                  final query = _searchQuery.trim().toLowerCase();
                  final filtered = scopeSales
                      .where((entry) {
                        if (!_includeVoided && entry.movement.isVoided) {
                          return false;
                        }
                        if (_selectedCategoryIds.isNotEmpty &&
                            !_selectedCategoryIds.contains(
                              entry.product.categoryId,
                            )) {
                          return false;
                        }
                        if (query.isNotEmpty) {
                          return ProductSkuGenerator.matchesSearchTokens(
                            query,
                            [
                              entry.product.sku,
                              entry.product.name,
                              entry.categoryName,
                              entry.person?.displayName ?? 'cliente general',
                            ],
                          );
                        }
                        return true;
                      })
                      .toList(growable: false);

                  var totalMoney = Money.zero;
                  var hasMoney = false;
                  for (final entry in filtered) {
                    if (!entry.movement.isVoided &&
                        entry.movement.totalCost != null) {
                      totalMoney = totalMoney + entry.movement.totalCost!;
                      hasMoney = true;
                    }
                  }

                  final toolbar = AppListToolbar(
                    count: filtered.length,
                    countLabel: filtered.length == 1 ? 'venta' : 'ventas',
                    showCounter: !compact,
                    subtitle: hasMoney
                        ? 'Total registrado: ${Formatters.formatMoney(totalMoney)}'
                        : 'En ${activePoint.name}',
                    searchBar: SmartSearchBar(
                      controller: _searchController,
                      labelText: 'Buscar venta por SKU, producto o cliente',
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                    ),
                    filterAnchor: SalesFilterAnchor(
                      activeCount: _activeFilterCount,
                      includeVoided: _includeVoided,
                      selectedCategoryIds: _selectedCategoryIds,
                      activeCategories: activeCategories,
                      countByCategory: countByCategory,
                      workSessions: reportsState.workSessions,
                      selectedSessionFilter: _manualSessionFilter,
                      countBySessionId: countBySessionId,
                      withoutSessionCount: withoutSessionCount,
                      timezoneId: activePoint.timezone,
                      onSessionFilterChanged: (filter) =>
                          setState(() => _manualSessionFilter = filter),
                      filteredCount: filtered.length,
                      totalCount: allSales.length,
                      onIncludeVoidedChanged: (value) =>
                          setState(() => _includeVoided = value),
                      onCategoriesChanged: (ids) =>
                          setState(() => _selectedCategoryIds = ids),
                      onClearAll: () => setState(() {
                        _selectedCategoryIds = const {};
                        _includeVoided = false;
                        _manualSessionFilter = null;
                      }),
                    ),
                  );

                  return ContentBounds(
                    child: SalesListSection(
                      toolbar: toolbar,
                      activePoint: activePoint,
                      invItems: invState.items,
                      scopeSales: scopeSales,
                      filtered: filtered,
                      hasOpenSession: openSession != null,
                      hasManualSessionFilter: _manualSessionFilter != null,
                      showSalesList: _showSalesList,
                      onShowSales: () => _setShowSalesList(true),
                      onGoToCatalog: widget.onGoToCatalog,
                      onOpenSession: onOpenSession,
                      onNewSale: onNewSale,
                      onVoidSale: (entry) =>
                          _voidSale(context, activePoint, entry),
                      onClearFilters: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _selectedCategoryIds = const {};
                          _includeVoided = false;
                          _manualSessionFilter = null;
                        });
                      },
                    ),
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

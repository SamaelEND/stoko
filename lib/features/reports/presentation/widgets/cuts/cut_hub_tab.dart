import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/extensions/notification_utils.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../inventory/domain/entities/category.dart';
import '../../../../inventory/domain/utils/product_sku_generator.dart';
import '../../../domain/entities/reconciliation_row.dart';
import '../../../domain/entities/reconciliation_snapshot.dart';
import 'cut_audit_modal.dart';
import '../report_active_filter_chips.dart';
import 'cut_category_section.dart';
import 'cuts_export_modal.dart';
import 'reconciliation_history_section.dart';

/// Sub-vistas de la sección unificada **Corte** en Reportes.
enum CutSegment { byProduct, byCategory, history }

/// Vista unificada de **Corte** con 3 segmentos (Por producto | Por categoría | Cortes),
/// diseñada para móvil y escritorio sin scroll horizontal entre vistas.
class CutHubTab extends StatefulWidget {
  const CutHubTab({
    super.key,
    required this.report,
    required this.categories,
    required this.snapshots,
    required this.selectedSegment,
    required this.onSegmentChanged,
    required this.onSaveSnapshot,
    this.timezoneId,
  });

  final ReconciliationReport report;
  final List<Category> categories;
  final List<ReconciliationSnapshot> snapshots;
  final CutSegment selectedSegment;
  final ValueChanged<CutSegment> onSegmentChanged;
  final Future<String?> Function(CreateReconciliationSnapshotParams params)
  onSaveSnapshot;
  final String? timezoneId;

  @override
  State<CutHubTab> createState() => _CutHubTabState();
}

class _CutHubTabState extends State<CutHubTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  CutStatusFilter _productStatusFilter = CutStatusFilter.all;
  Set<String> _selectedCategoryIds = const {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  DateTime? _lastCutDateForProduct(String productId) {
    for (final s in widget.snapshots) {
      if (s.productId == productId) return s.createdAt;
    }
    return null;
  }

  DateTime? _lastCutDateForCategory(String categoryId) {
    for (final s in widget.snapshots) {
      if (s.productId == null && s.categoryId == categoryId) return s.createdAt;
    }
    return null;
  }

  Future<void> _openProductCut(ReconciliationRow row) async {
    final saved = await showProductCutModal(
      context: context,
      servicePointId: widget.report.servicePointId,
      row: row,
      onSave: widget.onSaveSnapshot,
    );
    if (saved == true && mounted) {
      context.showNotificationSuccess(message: 'Corte por producto guardado.');
    }
  }

  Future<void> _openCategoryCut(
    Category category,
    List<ReconciliationRow> rows,
  ) async {
    final saved = await showCategoryCutModal(
      context: context,
      servicePointId: widget.report.servicePointId,
      category: category,
      categoryRows: rows,
      onSave: widget.onSaveSnapshot,
    );
    if (saved == true && mounted) {
      context.showNotificationSuccess(message: 'Corte por categoría guardado.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final lastOverallCut = widget.snapshots.isNotEmpty
        ? widget.snapshots.first.createdAt
        : null;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        context.pagePadding,
        context.pageTopPadding,
        context.pagePadding,
        0,
      ),
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppInsets.xl),
        children: [
          Wrap(
            spacing: AppInsets.md,
            runSpacing: AppInsets.sm,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: AppFilterSegmentedBar<CutSegment>(
                  selected: widget.selectedSegment,
                  options: [
                    const (CutSegment.byProduct, 'Por producto'),
                    const (CutSegment.byCategory, 'Por categoría'),
                    (CutSegment.history, 'Cortes (${widget.snapshots.length})'),
                  ],
                  onChanged: widget.onSegmentChanged,
                ),
              ),
              if (widget.selectedSegment == CutSegment.history &&
                  lastOverallCut != null)
                Text(
                  'Último corte: ${Formatters.formatDateTime(lastOverallCut, timezoneId: widget.timezoneId)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppInsets.md),
          switch (widget.selectedSegment) {
            CutSegment.byProduct => _buildByProductSection(context),
            CutSegment.byCategory => CutByCategorySection(
              reportRows: widget.report.rows,
              categories: widget.categories,
              lastCutForCategory: _lastCutDateForCategory,
              onOpenCategoryCut: _openCategoryCut,
              timezoneId: widget.timezoneId,
            ),
            CutSegment.history => ReconciliationHistorySection(
              snapshots: widget.snapshots,
              hasRows: widget.report.rows.isNotEmpty,
              embedded: true,
              onOpenCategoryReconciliation: () =>
                  widget.onSegmentChanged(CutSegment.byProduct),
            ),
          },
        ],
      ),
    );
  }

  Widget _buildByProductSection(BuildContext context) {
    final query = _searchQuery.trim();
    final filtered = widget.report.rows
        .where((row) {
          if (!matchesCutStatusFilter(
            _lastCutDateForProduct(row.product.id),
            _productStatusFilter,
            timezoneId: widget.timezoneId,
          )) {
            return false;
          }
          if (_selectedCategoryIds.isNotEmpty &&
              !_selectedCategoryIds.contains(row.product.categoryId)) {
            return false;
          }
          if (query.isNotEmpty) {
            return ProductSkuGenerator.matchesSearchTokens(query, [
              row.product.sku,
              row.product.name,
              row.categoryName,
            ]);
          }
          return true;
        })
        .toList(growable: false);

    final activeCategoryIds = {
      for (final row in widget.report.rows) row.product.categoryId,
    };
    final filterCategories = widget.categories
        .where((cat) => activeCategoryIds.contains(cat.id))
        .toList(growable: false);
    final activeFilterCount =
        (_productStatusFilter != CutStatusFilter.all ? 1 : 0) +
        (_selectedCategoryIds.isNotEmpty ? 1 : 0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppListToolbar(
          activeFilters: [
            if (_productStatusFilter != CutStatusFilter.all)
              AppActiveFilterChip(
                label: cutStatusFilterLabel(_productStatusFilter),
                onRemove: () =>
                    setState(() => _productStatusFilter = CutStatusFilter.all),
              ),
            for (final cat in filterCategories)
              if (_selectedCategoryIds.contains(cat.id))
                AppActiveFilterChip(
                  label: cat.name,
                  onRemove: () => setState(
                    () =>
                        _selectedCategoryIds = {..._selectedCategoryIds}
                          ..remove(cat.id),
                  ),
                ),
          ],
          onClearFilters: () => setState(() {
            _productStatusFilter = CutStatusFilter.all;
            _selectedCategoryIds = const {};
          }),
          searchBar: SmartSearchBar(
            controller: _searchController,
            labelText: 'Buscar producto o categoría',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          filterAnchor: AdaptiveFilterAnchor(
            activeCount: activeFilterCount,
            sheetTitle: 'Filtrar productos',
            contentBuilder: (_, close) {
              var localStatus = _productStatusFilter;
              var localCategoryIds = {..._selectedCategoryIds};
              return StatefulBuilder(
                builder: (context, setPanelState) {
                  final countByCategory = <String, int>{};
                  var localFilteredCount = 0;
                  for (final row in widget.report.rows) {
                    if (!matchesCutStatusFilter(
                      _lastCutDateForProduct(row.product.id),
                      localStatus,
                      timezoneId: widget.timezoneId,
                    )) {
                      continue;
                    }
                    countByCategory[row.product.categoryId] =
                        (countByCategory[row.product.categoryId] ?? 0) + 1;
                    if (localCategoryIds.isEmpty ||
                        localCategoryIds.contains(row.product.categoryId)) {
                      localFilteredCount++;
                    }
                  }
                  final localActiveCount =
                      (localStatus != CutStatusFilter.all ? 1 : 0) +
                      (localCategoryIds.isNotEmpty ? 1 : 0);

                  return AppFilterPanelFrame(
                    title: 'Filtros',
                    activeCount: localActiveCount,
                    filteredCount: localFilteredCount,
                    totalCount: widget.report.rows.length,
                    onClearAll: () {
                      setState(() {
                        _productStatusFilter = CutStatusFilter.all;
                        _selectedCategoryIds = const {};
                      });
                      setPanelState(() {
                        localStatus = CutStatusFilter.all;
                        localCategoryIds = <String>{};
                      });
                    },
                    onClose: close,
                    children: [
                      const AppFilterSectionLabel(label: 'Corte de hoy'),
                      const SizedBox(height: AppInsets.sm),
                      AppFilterSegmentedBar<CutStatusFilter>(
                        selected: localStatus,
                        options: const [
                          (CutStatusFilter.all, 'Todos'),
                          (CutStatusFilter.pendingToday, 'Sin corte hoy'),
                          (CutStatusFilter.cutToday, 'Cortados hoy'),
                        ],
                        onChanged: (value) {
                          setState(() => _productStatusFilter = value);
                          setPanelState(() => localStatus = value);
                        },
                      ),
                      if (filterCategories.isNotEmpty) ...[
                        const SizedBox(height: AppInsets.lg),
                        AppFilterSectionLabel(
                          label: 'Categoría',
                          actionLabel: localCategoryIds.isNotEmpty
                              ? 'Todas'
                              : null,
                          onAction: () {
                            setState(() => _selectedCategoryIds = const {});
                            setPanelState(() => localCategoryIds = <String>{});
                          },
                        ),
                        const SizedBox(height: AppInsets.xs),
                        for (final category in filterCategories)
                          AppFilterCheckRow(
                            label: category.name,
                            count: countByCategory[category.id] ?? 0,
                            checked: localCategoryIds.contains(category.id),
                            onTap: () {
                              final next = {...localCategoryIds};
                              if (!next.add(category.id)) {
                                next.remove(category.id);
                              }
                              setState(() => _selectedCategoryIds = next);
                              setPanelState(() => localCategoryIds = next);
                            },
                          ),
                      ],
                    ],
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: AppInsets.md),
        if (filtered.isEmpty)
          GenericEmptyState(
            icon: Icons.fact_check_outlined,
            title: widget.report.rows.isEmpty
                ? 'Sin productos con movimientos'
                : 'Sin resultados',
            subtitle: widget.report.rows.isEmpty
                ? 'Registra compras o movimientos en este punto para realizar cortes.'
                : 'Ajusta el término de búsqueda o limpia los filtros.',
            actionLabel: widget.report.rows.isEmpty ? null : 'Limpiar filtros',
            onAction: widget.report.rows.isEmpty
                ? null
                : () {
                    _searchController.clear();
                    setState(() {
                      _searchQuery = '';
                      _productStatusFilter = CutStatusFilter.all;
                      _selectedCategoryIds = const {};
                    });
                  },
          )
        else if (context.isCompact)
          for (final row in filtered) ...[
            _buildProductCard(context, row),
            const SizedBox(height: AppInsets.sm),
          ]
        else
          _buildProductsTable(context, filtered),
      ],
    );
  }

  Widget _buildProductCard(BuildContext context, ReconciliationRow row) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final lastCut = _lastCutDateForProduct(row.product.id);

    return AppDataListCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            row.product.name,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            row.categoryName,
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppInsets.sm),
          CutStockSummaryWrap(
            warehouse: row.actualWarehouse,
            sales: row.actualSales,
            unit: row.product.baseUnit,
            allowDecimals: row.product.allowDecimals,
          ),
          const SizedBox(height: AppInsets.sm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  lastCut == null
                      ? 'Sin corte'
                      : 'Último corte: ${Formatters.formatDateTime(lastCut, timezoneId: widget.timezoneId)}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(width: AppInsets.sm),
              IconButton.filledTonal(
                tooltip: 'Hacer corte',
                icon: const Icon(Icons.fact_check_outlined),
                onPressed: () => _openProductCut(row),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProductsTable(
    BuildContext context,
    List<ReconciliationRow> rows,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AppDataTableCard(
      columns: const [
        DataColumn(label: Text('Producto')),
        DataColumn(label: Text('Categoría')),
        DataColumn(label: Text('Bodega'), numeric: true),
        DataColumn(label: Text('Venta'), numeric: true),
        DataColumn(label: Text('Total'), numeric: true),
        DataColumn(label: Text('Último corte')),
        DataColumn(label: Text('Acción')),
      ],
      rows: rows.map((row) {
        final allow = row.product.allowDecimals;
        final unit = row.product.baseUnit;
        final lastCut = _lastCutDateForProduct(row.product.id);
        return DataRow(
          cells: [
            DataCell(
              Text(
                row.product.sku.isNotEmpty
                    ? '${row.product.sku} · ${row.product.name}'
                    : row.product.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            DataCell(Text(row.categoryName)),
            DataCell(
              Text('${row.actualWarehouse.format(allowDecimals: allow)} $unit'),
            ),
            DataCell(
              Text('${row.actualSales.format(allowDecimals: allow)} $unit'),
            ),
            DataCell(
              Text(
                '${row.actualFinal.format(allowDecimals: allow)} $unit',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.primary,
                ),
              ),
            ),
            DataCell(
              Text(
                lastCut == null
                    ? 'Sin corte'
                    : Formatters.formatDateTime(
                        lastCut,
                        timezoneId: widget.timezoneId,
                      ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            DataCell(
              FilledButton.tonal(
                onPressed: () => _openProductCut(row),
                child: const Text('Hacer corte'),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }
}

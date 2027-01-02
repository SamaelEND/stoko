import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../../core/utils/timezone_controller.dart';
import '../../../../../core/value_objects/quantity.dart';
import '../../../../inventory/domain/entities/category.dart';
import '../../../domain/entities/reconciliation_row.dart';
import '../report_active_filter_chips.dart';
import 'cuts_export_modal.dart';

/// Filtro por estado de corte del día actual en la zona horaria configurada.
enum CutStatusFilter { all, pendingToday, cutToday }

/// Evalúa si [lastCut] cumple el filtro de corte respecto al día actual.
bool matchesCutStatusFilter(
  DateTime? lastCut,
  CutStatusFilter filter, {
  String? timezoneId,
}) {
  if (filter == CutStatusFilter.all) return true;
  final cutToday = _isCutToday(lastCut, timezoneId: timezoneId);
  return filter == CutStatusFilter.cutToday ? cutToday : !cutToday;
}

bool _isCutToday(DateTime? lastCut, {String? timezoneId}) {
  if (lastCut == null) return false;
  final now = toConfiguredTimezone(
    DateTime.now().toUtc(),
    timezoneId: timezoneId,
  );
  final cut = toConfiguredTimezone(lastCut, timezoneId: timezoneId);
  return cut.year == now.year && cut.month == now.month && cut.day == now.day;
}

/// Sección **Por categoría** del módulo Corte: buscador, filtro por estado de
/// corte del día, [AppDataTableCard] en escritorio/tablet y tarjetas en móvil.
class CutByCategorySection extends StatefulWidget {
  const CutByCategorySection({
    super.key,
    required this.reportRows,
    required this.categories,
    required this.lastCutForCategory,
    required this.onOpenCategoryCut,
    this.timezoneId,
  });

  final List<ReconciliationRow> reportRows;
  final List<Category> categories;
  final DateTime? Function(String categoryId) lastCutForCategory;
  final void Function(Category category, List<ReconciliationRow> rows)
  onOpenCategoryCut;
  final String? timezoneId;

  @override
  State<CutByCategorySection> createState() => _CutByCategorySectionState();
}

class _CutByCategorySectionState extends State<CutByCategorySection> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  CutStatusFilter _statusFilter = CutStatusFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rowsByCategory = <String, List<ReconciliationRow>>{};
    for (final row in widget.reportRows) {
      rowsByCategory.putIfAbsent(row.product.categoryId, () => []).add(row);
    }
    final activeCategories = widget.categories
        .where((c) => rowsByCategory.containsKey(c.id))
        .toList(growable: false);

    if (activeCategories.isEmpty) {
      return const GenericEmptyState(
        icon: Icons.category_outlined,
        title: 'Sin categorías con movimientos',
        subtitle: 'Registra movimientos en tus productos para poder hacer cortes por categoría.',
      );
    }

    final query = _searchQuery.trim().toLowerCase();
    final filtered = activeCategories
        .where((cat) {
          if (!matchesCutStatusFilter(
            widget.lastCutForCategory(cat.id),
            _statusFilter,
            timezoneId: widget.timezoneId,
          )) {
            return false;
          }
          if (query.isNotEmpty) {
            return cat.name.toLowerCase().contains(query) ||
                cat.code.toLowerCase().contains(query);
          }
          return true;
        })
        .toList(growable: false);

    final activeFilterCount = _statusFilter != CutStatusFilter.all ? 1 : 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppListToolbar(
          activeFilters: [
            if (_statusFilter != CutStatusFilter.all)
              AppActiveFilterChip(
                label: cutStatusFilterLabel(_statusFilter),
                onRemove: () =>
                    setState(() => _statusFilter = CutStatusFilter.all),
              ),
          ],
          onClearFilters: () =>
              setState(() => _statusFilter = CutStatusFilter.all),
          searchBar: SmartSearchBar(
            controller: _searchController,
            labelText: 'Buscar categoría',
            onChanged: (value) => setState(() => _searchQuery = value),
          ),
          filterAnchor: AdaptiveFilterAnchor(
            activeCount: activeFilterCount,
            sheetTitle: 'Filtrar categorías',
            contentBuilder: (_, close) {
              var localStatus = _statusFilter;
              return StatefulBuilder(
                builder: (context, setPanelState) {
                  final localCount = activeCategories
                      .where(
                        (cat) => matchesCutStatusFilter(
                          widget.lastCutForCategory(cat.id),
                          localStatus,
                          timezoneId: widget.timezoneId,
                        ),
                      )
                      .length;
                  return AppFilterPanelFrame(
                    title: 'Filtros',
                    activeCount: localStatus != CutStatusFilter.all ? 1 : 0,
                    filteredCount: localCount,
                    totalCount: activeCategories.length,
                    onClearAll: () {
                      setState(() => _statusFilter = CutStatusFilter.all);
                      setPanelState(() => localStatus = CutStatusFilter.all);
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
                          setState(() => _statusFilter = value);
                          setPanelState(() => localStatus = value);
                        },
                      ),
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
            icon: Icons.search_off_rounded,
            title: 'Sin resultados',
            subtitle: 'Ninguna categoría coincide con tu búsqueda o filtro.',
            actionLabel: 'Limpiar filtros',
            onAction: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
                _statusFilter = CutStatusFilter.all;
              });
            },
          )
        else if (!context.isCompact)
          _buildTable(context, filtered, rowsByCategory)
        else
          for (final cat in filtered) ...[
            _buildCard(context, cat, rowsByCategory[cat.id]!),
            const SizedBox(height: AppInsets.sm),
          ],
      ],
    );
  }

  Widget _buildTable(
    BuildContext context,
    List<Category> activeCategories,
    Map<String, List<ReconciliationRow>> rowsByCategory,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;

    return AppDataTableCard(
      columns: const [
        DataColumn(label: Text('Categoría')),
        DataColumn(label: Text('Productos'), numeric: true),
        DataColumn(label: Text('Unidades')),
        DataColumn(label: Text('Bodega'), numeric: true),
        DataColumn(label: Text('Venta'), numeric: true),
        DataColumn(label: Text('Total'), numeric: true),
        DataColumn(label: Text('Último corte')),
        DataColumn(label: Text('Acción')),
      ],
      rows: activeCategories.map((cat) {
        final rows = rowsByCategory[cat.id]!;
        final summary = _summarize(rows);
        final lastCut = widget.lastCutForCategory(cat.id);

        return DataRow(
          cells: [
            DataCell(
              Text(
                cat.name,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            DataCell(Text('${rows.length}')),
            DataCell(
              Text(
                summary.units.join(', '),
                style: summary.isMixed
                    ? theme.textTheme.bodySmall?.copyWith(
                        color: custom.feedbackWarning,
                        fontWeight: FontWeight.w700,
                      )
                    : null,
              ),
            ),
            DataCell(
              Text(
                summary.isMixed
                    ? 'Mixtas'
                    : '${summary.warehouse.format(allowDecimals: summary.allowDecimals)} ${summary.unit}',
              ),
            ),
            DataCell(
              Text(
                summary.isMixed
                    ? 'Mixtas'
                    : '${summary.sales.format(allowDecimals: summary.allowDecimals)} ${summary.unit}',
              ),
            ),
            DataCell(
              Text(
                summary.isMixed
                    ? 'Elegir unidad'
                    : '${(summary.warehouse + summary.sales).format(allowDecimals: summary.allowDecimals)} ${summary.unit}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: summary.isMixed
                      ? custom.feedbackWarning
                      : colors.primary,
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
                onPressed: () => widget.onOpenCategoryCut(cat, rows),
                child: const Text('Hacer corte'),
              ),
            ),
          ],
        );
      }).toList(),
    );
  }

  Widget _buildCard(
    BuildContext context,
    Category category,
    List<ReconciliationRow> rows,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final summary = _summarize(rows);
    final lastCut = widget.lastCutForCategory(category.id);

    return AppDataListCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            category.name,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            '${rows.length} ${rows.length == 1 ? 'producto' : 'productos'} · Unidades: ${summary.units.join(', ')}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppInsets.sm),
          if (summary.isMixed)
            Text(
              'Unidades mixtas: al hacer corte elegirás qué unidad contar.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: custom.feedbackWarning,
                fontWeight: FontWeight.w600,
              ),
            )
          else
            CutStockSummaryWrap(
              warehouse: summary.warehouse,
              sales: summary.sales,
              unit: summary.unit,
              allowDecimals: summary.allowDecimals,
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
                onPressed: () => widget.onOpenCategoryCut(category, rows),
              ),
            ],
          ),
        ],
      ),
    );
  }

  ({
    Set<String> units,
    bool isMixed,
    String unit,
    bool allowDecimals,
    Quantity warehouse,
    Quantity sales,
  })
  _summarize(List<ReconciliationRow> rows) {
    final units = rows.map((r) => r.product.baseUnit).toSet();
    final isMixed = units.length > 1;
    final allow = rows.any((r) => r.product.allowDecimals);
    var warehouse = Quantity.zero;
    var sales = Quantity.zero;
    if (!isMixed) {
      for (final r in rows) {
        warehouse = warehouse + r.actualWarehouse;
        sales = sales + r.actualSales;
      }
    }
    return (
      units: units,
      isMixed: isMixed,
      unit: units.first,
      allowDecimals: allow,
      warehouse: warehouse,
      sales: sales,
    );
  }
}

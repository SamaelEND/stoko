import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/day_filter.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../catalogs/domain/entities/category.dart';
import '../../../inventory/domain/entities/movement_type.dart';
import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../domain/entities/movement_log_entry.dart';
import '../../domain/utils/report_exporter.dart';
import '../../domain/utils/sales_history_filter.dart';
import 'report_detail_page.dart';
import 'sales_history_filter_panel.dart';

/// Sub-sección de solo lectura `Reportes › Ventas`: historial de ventas y
/// devoluciones filtrable por un día específico o por sesión de trabajo.
class SalesHistoryTab extends StatefulWidget {
  const SalesHistoryTab({
    super.key,
    required this.entries,
    required this.categories,
    this.workSessions = const [],
    this.timezoneId,
    required this.servicePointName,
  });

  final List<MovementLogEntry> entries;
  final List<Category> categories;
  final List<WorkSession> workSessions;
  final String? timezoneId;
  final String servicePointName;

  @override
  State<SalesHistoryTab> createState() => _SalesHistoryTabState();
}

class _SalesHistoryTabState extends State<SalesHistoryTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  DayFilter _dayFilter = const DayFilter.all();
  final Set<int> _selectedSessionIds = {};
  bool _filterWithoutSession = false;
  final Set<int> _selectedCategoryIds = {};
  bool _includeVoided = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _searchQuery = '';
      _dayFilter = const DayFilter.all();
      _selectedSessionIds.clear();
      _filterWithoutSession = false;
      _selectedCategoryIds.clear();
      _includeVoided = false;
    });
  }

  String _sessionLabelFor(int? sessionId) {
    if (sessionId == null) return 'Sin sesión';
    for (final session in widget.workSessions) {
      if (session.id == sessionId) {
        return formatWorkSessionLabel(session, timezoneId: widget.timezoneId);
      }
    }
    return 'Sesión #$sessionId';
  }

  String _buildToolbarSubtitle(SalesHistoryResult result) {
    final parts = <String>[];
    if (_dayFilter.isActive) {
      parts.add(_dayFilter.formatLabel(timezoneId: widget.timezoneId));
    }
    if (result.returnsCount > 0) {
      final label = result.returnsCount == 1 ? 'devolución' : 'devoluciones';
      parts.add('${result.returnsCount} $label');
    }
    if (result.hasMoney) {
      final totalLabel = result.returnsCount > 0 ? 'Total neto' : 'Total';
      parts.add('$totalLabel: ${Formatters.formatMoney(result.totalMoney)}');
    }
    if (parts.isEmpty) return 'En ${widget.servicePointName}';
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final criteria = SalesHistoryFilterCriteria(
      dayFilter: _dayFilter,
      selectedSessionIds: _selectedSessionIds,
      filterWithoutSession: _filterWithoutSession,
      selectedCategoryIds: _selectedCategoryIds,
      includeVoided: _includeVoided,
      searchQuery: _searchQuery,
    );
    final result = SalesHistoryFilter.evaluate(
      allEntries: widget.entries,
      workSessions: widget.workSessions,
      criteria: criteria,
      timezoneId: widget.timezoneId,
    );
    final filtered = result.filteredEntries;

    return Padding(
      padding: EdgeInsets.all(context.pagePadding),
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppInsets.xl),
        children: [
          AppListToolbar(
            count: filtered.length,
            countLabel: filtered.length == 1 ? 'registro' : 'registros',
            showCounter: !context.isCompact,
            subtitle: _buildToolbarSubtitle(result),
            searchBar: SmartSearchBar(
              controller: _searchController,
              labelText: 'Buscar venta por SKU, producto o cliente',
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            filterAnchor: AdaptiveFilterAnchor(
              activeCount: criteria.activeFilterCount,
              sheetTitle: 'Filtrar historial de ventas',
              contentBuilder: (filterContext, close) {
                return SalesHistoryFilterPanel(
                  dayFilter: _dayFilter,
                  visibleSessions: result.visibleSessions,
                  selectedSessionIds: _selectedSessionIds,
                  filterWithoutSession: _filterWithoutSession,
                  countBySessionId: result.countBySessionId,
                  withoutSessionCount: result.withoutSessionCount,
                  categories: widget.categories,
                  selectedCategoryIds: _selectedCategoryIds,
                  countByCategory: result.countByCategory,
                  includeVoided: _includeVoided,
                  filteredCount: filtered.length,
                  totalCount: result.allSalesEntries.length,
                  timezoneId: widget.timezoneId,
                  onDayFilterChanged: (next) =>
                      setState(() => _dayFilter = next),
                  onToggleSession: (id) => setState(() {
                    if (!_selectedSessionIds.remove(id)) {
                      _selectedSessionIds.add(id);
                    }
                  }),
                  onToggleWithoutSession: () => setState(
                    () => _filterWithoutSession = !_filterWithoutSession,
                  ),
                  onClearSessions: () => setState(() {
                    _selectedSessionIds.clear();
                    _filterWithoutSession = false;
                  }),
                  onToggleCategory: (id) => setState(() {
                    if (!_selectedCategoryIds.remove(id)) {
                      _selectedCategoryIds.add(id);
                    }
                  }),
                  onClearCategories: () => setState(_selectedCategoryIds.clear),
                  onIncludeVoidedChanged: (v) =>
                      setState(() => _includeVoided = v),
                  onClearAll: _clearAllFilters,
                  onClose: close,
                );
              },
            ),
          ),
          const SizedBox(height: AppInsets.md),
          if (filtered.isEmpty)
            GenericEmptyState(
              icon: Icons.point_of_sale_outlined,
              title: result.allSalesEntries.isEmpty
                  ? 'Sin ventas registradas'
                  : 'Sin resultados para este filtro',
              subtitle: result.allSalesEntries.isEmpty
                  ? 'Las ventas y devoluciones de ${widget.servicePointName} aparecerán aquí.'
                  : 'Prueba con otra fecha, sesión o limpia los filtros activos.',
              actionLabel: result.allSalesEntries.isEmpty
                  ? null
                  : 'Limpiar filtros',
              onAction: result.allSalesEntries.isEmpty
                  ? null
                  : _clearAllFilters,
            )
          else if (context.isCompact)
            for (final entry in filtered) ...[
              _buildMobileCard(context, entry),
              const SizedBox(height: AppInsets.sm),
            ]
          else
            _buildDesktopTable(context, filtered),
        ],
      ),
    );
  }

  Widget _buildDesktopTable(
    BuildContext context,
    List<MovementLogEntry> entries,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;

    return AppDataTableCard(
      columnSpacing: AppInsets.lg,
      columns: const [
        DataColumn(label: Text('Fecha')),
        DataColumn(label: Text('Tipo')),
        DataColumn(label: Text('Producto')),
        DataColumn(label: Text('Cantidad'), numeric: true),
        DataColumn(label: Text('Cliente')),
        DataColumn(label: Text('Sesión')),
        DataColumn(label: Text('Monto'), numeric: true),
        DataColumn(label: Text('Estado')),
        DataColumn(label: Text('Nota')),
      ],
      rows: entries
          .map((entry) {
            final m = entry.movement;
            final isReturn = m.type == MovementType.customerReturn;
            final qty = m.quantity.format(
              allowDecimals: entry.product.allowDecimals,
            );
            final strike = m.isVoided
                ? const TextStyle(decoration: TextDecoration.lineThrough)
                : null;
            final amountText = m.totalCost == null
                ? '—'
                : (isReturn
                      ? '-${Formatters.formatMoney(m.totalCost!)}'
                      : Formatters.formatMoney(m.totalCost!));
            final noteText = (m.note != null && m.note!.trim().isNotEmpty)
                ? m.note!.trim()
                : '—';

            return DataRow(
              cells: [
                DataCell(
                  Text(
                    Formatters.formatDateTime(
                      m.createdAt,
                      timezoneId: widget.timezoneId,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    ReportExporter.movementTypeLabel(m.type),
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: m.isVoided
                          ? colors.error
                          : (isReturn
                                ? custom.feedbackWarning
                                : custom.feedbackSuccess),
                      decoration: m.isVoided
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
                DataCell(
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppInsets.sm),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          entry.product.name,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            decoration: m.isVoided
                                ? TextDecoration.lineThrough
                                : null,
                          ),
                        ),
                        Text(
                          entry.product.sku.isNotEmpty
                              ? '${entry.product.sku} · ${entry.categoryName}'
                              : entry.categoryName,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    '$qty ${entry.product.baseUnit}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      decoration: m.isVoided
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    entry.person?.displayName ?? 'Cliente general',
                    style: strike,
                  ),
                ),
                DataCell(
                  Text(
                    _sessionLabelFor(m.sessionId),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    amountText,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: m.totalCost != null ? FontWeight.w600 : null,
                      color: m.totalCost == null
                          ? colors.onSurfaceVariant
                          : (m.isVoided
                                ? colors.error
                                : (isReturn
                                      ? custom.feedbackWarning
                                      : custom.feedbackSuccess)),
                      decoration: m.isVoided
                          ? TextDecoration.lineThrough
                          : null,
                    ),
                  ),
                ),
                DataCell(
                  Text(
                    m.isVoided ? 'Anulada' : 'Vigente',
                    style: theme.textTheme.labelMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: m.isVoided ? colors.error : custom.feedbackSuccess,
                    ),
                  ),
                ),
                DataCell(
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: Text(
                      noteText,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ),
                ),
              ],
            );
          })
          .toList(growable: false),
    );
  }

  Widget _buildMobileCard(BuildContext context, MovementLogEntry entry) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final custom = context.customColors;
    final m = entry.movement;
    final isReturn = m.type == MovementType.customerReturn;
    final qty = m.quantity.format(allowDecimals: entry.product.allowDecimals);
    final qtyLabel = '$qty ${entry.product.baseUnit}';
    final dateLabel = Formatters.formatDateTime(
      m.createdAt,
      timezoneId: widget.timezoneId,
    );
    final typeLabel = ReportExporter.movementTypeLabel(m.type);
    final accent = m.isVoided
        ? colors.error
        : (isReturn ? custom.feedbackWarning : custom.feedbackSuccess);

    return AppDataListCard(
      onTap: () => openReportDetailPage(
        context,
        title: entry.product.name,
        subtitle: entry.product.sku.isNotEmpty
            ? '${entry.product.sku} · ${entry.categoryName}'
            : entry.categoryName,
        highlightLabel: 'Cantidad',
        highlightValue: qtyLabel,
        entries: [
          ReportDetailEntry(label: 'Tipo', value: typeLabel),
          ReportDetailEntry(label: 'Fecha', value: dateLabel),
          ReportDetailEntry(
            label: 'Cliente',
            value: entry.person?.displayName ?? 'Cliente general',
          ),
          ReportDetailEntry(
            label: 'Sesión',
            value: _sessionLabelFor(m.sessionId),
          ),
          ReportDetailEntry(
            label: 'Estado',
            value: m.isVoided ? 'Anulada' : 'Vigente',
          ),
          if (m.totalCost != null)
            ReportDetailEntry(
              label: isReturn ? 'Monto devuelto' : 'Monto',
              value: isReturn
                  ? '-${Formatters.formatMoney(m.totalCost!)}'
                  : Formatters.formatMoney(m.totalCost!),
            ),
          if (m.note != null && m.note!.trim().isNotEmpty)
            ReportDetailEntry(label: 'Nota', value: m.note!.trim()),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.product.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: m.isVoided ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: AppInsets.xs),
                Text(
                  '$typeLabel · ${entry.person?.displayName ?? 'Cliente general'} · $dateLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (m.totalCost != null || m.isVoided) ...[
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    [
                      if (m.totalCost != null)
                        isReturn
                            ? '-${Formatters.formatMoney(m.totalCost!)}'
                            : Formatters.formatMoney(m.totalCost!),
                      if (m.isVoided) 'Anulada',
                    ].join(' · '),
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: accent,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: AppInsets.sm),
          Text(
            qtyLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: accent,
              decoration: m.isVoided ? TextDecoration.lineThrough : null,
            ),
          ),
        ],
      ),
    );
  }
}

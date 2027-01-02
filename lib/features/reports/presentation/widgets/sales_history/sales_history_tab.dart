import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/day_filter.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../inventory/domain/entities/category.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../../inventory/domain/entities/movement_type.dart';
import '../../../../service_points/domain/entities/work_session.dart';
import '../../../../service_points/domain/entities/work_shift.dart';
import '../../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../../domain/entities/movement_log_entry.dart';
import '../../../domain/utils/report_exporter.dart';
import '../../../domain/utils/sales_history_filter.dart';
import '../report_detail_page.dart';
import '../report_active_filter_chips.dart';
import 'sales_history_filter_panel.dart';

/// Sub-sección de solo lectura `Reportes › Ventas`: historial de ventas y
/// devoluciones filtrable por un día específico o por sesión de trabajo.
class SalesHistoryTab extends StatefulWidget {
  const SalesHistoryTab({
    super.key,
    required this.entries,
    required this.categories,
    this.people = const [],
    this.workSessions = const [],
    this.workShifts = const [],
    this.timezoneId,
    required this.servicePointName,
  });

  final List<MovementLogEntry> entries;
  final List<Category> categories;
  final List<Person> people;
  final List<WorkSession> workSessions;
  final List<WorkShift> workShifts;
  final String? timezoneId;
  final String servicePointName;

  @override
  State<SalesHistoryTab> createState() => _SalesHistoryTabState();
}

class _SalesHistoryTabState extends State<SalesHistoryTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  DayFilter _dayFilter = const DayFilter.all();
  final Set<String> _selectedSessionIds = {};
  final Set<String> _selectedShiftIds = {};
  bool _filterWithoutSession = false;
  final Set<String> _selectedCategoryIds = {};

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
      _selectedShiftIds.clear();
      _filterWithoutSession = false;
      _selectedCategoryIds.clear();
    });
  }

  Map<String, String> get _personNamesById => {
    for (final p in widget.people) p.id: p.displayName,
  };

  String _sessionLabelFor(String? sessionId, {String? shiftId}) {
    if (sessionId == null) return 'Sin sesión';
    String base = 'Sesión #$sessionId';
    for (final session in widget.workSessions) {
      if (session.id == sessionId) {
        base = formatWorkSessionLabel(session, timezoneId: widget.timezoneId);
        break;
      }
    }
    if (shiftId != null) {
      final sessionShifts = widget.workShifts
          .where((s) => s.sessionId == sessionId)
          .toList(growable: false);
      final idx = sessionShifts.indexWhere((s) => s.id == shiftId);
      if (idx != -1) {
        final shift = sessionShifts[idx];
        final personName = shift.personId == null
            ? null
            : _personNamesById[shift.personId!];
        final tag = personName ?? shift.label?.trim();
        if (tag != null && tag.isNotEmpty) {
          return '$base · $tag';
        }
      }
    }
    return base;
  }

  @override
  Widget build(BuildContext context) {
    final criteria = SalesHistoryFilterCriteria(
      dayFilter: _dayFilter,
      selectedSessionIds: _selectedSessionIds,
      selectedShiftIds: _selectedShiftIds,
      filterWithoutSession: _filterWithoutSession,
      selectedCategoryIds: _selectedCategoryIds,
      searchQuery: _searchQuery,
    );
    final result = SalesHistoryFilter.evaluate(
      allEntries: widget.entries,
      workSessions: widget.workSessions,
      workShifts: widget.workShifts,
      criteria: criteria,
      timezoneId: widget.timezoneId,
    );
    final filtered = result.filteredEntries;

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
          AppListToolbar(
            activeFilters: buildReportActiveFilterChips(
              dayFilter: _dayFilter,
              onResetDay: () =>
                  setState(() => _dayFilter = const DayFilter.all()),
              selectedSessionIds: _selectedSessionIds,
              workSessions: widget.workSessions,
              onRemoveSession: (id) => setState(() {
                _selectedSessionIds.remove(id);
                _selectedShiftIds.removeAll(
                  widget.workShifts
                      .where((s) => s.sessionId == id)
                      .map((s) => s.id),
                );
              }),
              filterWithoutSession: _filterWithoutSession,
              onRemoveWithoutSession: () =>
                  setState(() => _filterWithoutSession = false),
              selectedCategoryIds: _selectedCategoryIds,
              categories: widget.categories,
              onRemoveCategory: (id) =>
                  setState(() => _selectedCategoryIds.remove(id)),
              timezoneId: widget.timezoneId,
            ),
            onClearFilters: () => setState(() {
              _dayFilter = const DayFilter.all();
              _selectedSessionIds.clear();
              _selectedShiftIds.clear();
              _filterWithoutSession = false;
              _selectedCategoryIds.clear();
            }),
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
                  workShifts: widget.workShifts,
                  personNamesById: _personNamesById,
                  selectedSessionIds: _selectedSessionIds,
                  selectedShiftIds: _selectedShiftIds,
                  filterWithoutSession: _filterWithoutSession,
                  countBySessionId: result.countBySessionId,
                  countByShiftId: result.countByShiftId,
                  withoutSessionCount: result.withoutSessionCount,
                  categories: widget.categories,
                  selectedCategoryIds: _selectedCategoryIds,
                  countByCategory: result.countByCategory,
                  filteredCount: filtered.length,
                  totalCount: result.allSalesEntries.length,
                  timezoneId: widget.timezoneId,
                  onDayFilterChanged: (next) =>
                      setState(() => _dayFilter = next),
                  onToggleSession: (id) => setState(() {
                    if (!_selectedSessionIds.remove(id)) {
                      _selectedSessionIds.add(id);
                    } else {
                      final shiftIds = widget.workShifts
                          .where((s) => s.sessionId == id)
                          .map((s) => s.id);
                      _selectedShiftIds.removeAll(shiftIds);
                    }
                  }),
                  onToggleShift: (shiftId, sessionId) => setState(() {
                    _selectedSessionIds.add(sessionId);
                    if (!_selectedShiftIds.remove(shiftId)) {
                      _selectedShiftIds.add(shiftId);
                    }
                  }),
                  onToggleWithoutSession: () => setState(
                    () => _filterWithoutSession = !_filterWithoutSession,
                  ),
                  onClearSessions: () => setState(() {
                    _selectedSessionIds.clear();
                    _selectedShiftIds.clear();
                    _filterWithoutSession = false;
                  }),
                  onToggleCategory: (id) => setState(() {
                    if (!_selectedCategoryIds.remove(id)) {
                      _selectedCategoryIds.add(id);
                    }
                  }),
                  onClearCategories: () => setState(_selectedCategoryIds.clear),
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
        DataColumn(label: Text('Nota')),
      ],
      rows: entries
          .map((entry) {
            final m = entry.movement;
            final isReturn = m.type == MovementType.customerReturn;
            final accent = isReturn
                ? custom.feedbackWarning
                : custom.feedbackSuccess;
            final qty = m.quantity.format(
              allowDecimals: entry.product.allowDecimals,
            );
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
                      color: accent,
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
                          entry.productDisplayName,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w600,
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
                    ),
                  ),
                ),
                DataCell(Text(entry.person?.displayName ?? 'Cliente general')),
                DataCell(
                  Text(
                    _sessionLabelFor(m.sessionId, shiftId: m.shiftId),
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
                          : accent,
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
    final accent = isReturn ? custom.feedbackWarning : custom.feedbackSuccess;

    return AppDataListCard(
      onTap: () => openReportDetailPage(
        context,
        title: entry.productDisplayName,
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
            value: _sessionLabelFor(m.sessionId, shiftId: m.shiftId),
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
                  entry.productDisplayName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppInsets.xs),
                Text(
                  '$typeLabel · ${entry.person?.displayName ?? 'Cliente general'} · $dateLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
                if (m.totalCost != null) ...[
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    isReturn
                        ? '-${Formatters.formatMoney(m.totalCost!)}'
                        : Formatters.formatMoney(m.totalCost!),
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
            ),
          ),
        ],
      ),
    );
  }
}

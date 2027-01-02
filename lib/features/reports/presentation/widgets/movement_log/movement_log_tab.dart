import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/day_filter.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../inventory/domain/entities/category.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../../inventory/domain/utils/product_sku_generator.dart';
import '../../../../inventory/domain/entities/movement_type.dart';
import '../../../../inventory/domain/entities/stock_zone.dart';
import '../../../../service_points/domain/entities/work_session.dart';
import '../../../../service_points/domain/entities/work_shift.dart';
import '../../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../../domain/entities/movement_log_entry.dart';
import '../../../domain/utils/report_exporter.dart';
import 'movement_log_filter_panel.dart';
import '../report_active_filter_chips.dart';
import '../report_detail_page.dart';

/// Pestaña de Bitácora con filtros combinables y exportación CSV.
class MovementLogTab extends StatefulWidget {
  const MovementLogTab({
    super.key,
    required this.entries,
    required this.categories,
    required this.people,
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
  State<MovementLogTab> createState() => _MovementLogTabState();
}

class _MovementLogTabState extends State<MovementLogTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  DayFilter _dayFilter = const DayFilter.all();
  final Set<String> _selectedCategoryIds = {};
  final Set<String> _selectedPersonIds = {};
  final Set<MovementType> _selectedTypes = {};
  final Set<String> _selectedSessionIds = {};
  final Set<String> _selectedShiftIds = {};
  bool _filterWithoutSession = false;

  void _removeSession(String id) => setState(() {
    _selectedSessionIds.remove(id);
    _selectedShiftIds.removeAll(
      widget.workShifts.where((s) => s.sessionId == id).map((s) => s.id),
    );
  });

  void _clearFilters({bool includeSearch = false}) {
    if (includeSearch) _searchController.clear();
    setState(() {
      if (includeSearch) _searchQuery = '';
      _dayFilter = const DayFilter.all();
      _selectedCategoryIds.clear();
      _selectedPersonIds.clear();
      _selectedTypes.clear();
      _selectedSessionIds.clear();
      _selectedShiftIds.clear();
      _filterWithoutSession = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount =>
      (_dayFilter.isActive ? 1 : 0) +
      _selectedCategoryIds.length +
      _selectedPersonIds.length +
      _selectedTypes.length +
      _selectedSessionIds.length +
      _selectedShiftIds.length +
      (_filterWithoutSession ? 1 : 0);

  bool _matchesSessionFilter(
    String? sessionId,
    String? shiftId,
    Map<String, String> shiftSessionById,
  ) {
    return matchesSessionAndShiftFilter(
      sessionId: sessionId,
      shiftId: shiftId,
      selectedSessionIds: _selectedSessionIds,
      selectedShiftIds: _selectedShiftIds,
      includeWithoutSession: _filterWithoutSession,
      shiftSessionById: shiftSessionById,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _searchQuery.trim().toLowerCase();

    final sessionsById = <String, WorkSession>{
      for (final s in widget.workSessions) s.id: s,
    };
    final shiftSessionById = <String, String>{
      for (final sh in widget.workShifts) sh.id: sh.sessionId,
    };

    DateTime businessDateFor(MovementLogEntry entry) {
      final sid = entry.movement.sessionId;
      if (sid != null) {
        final session = sessionsById[sid];
        if (session != null) return session.openedAt;
      }
      return entry.movement.createdAt;
    }

    final filtered = widget.entries
        .where((entry) {
          if (!_dayFilter.matches(
            businessDateFor(entry),
            timezoneId: widget.timezoneId,
          )) {
            return false;
          }
          if (_selectedCategoryIds.isNotEmpty &&
              !_selectedCategoryIds.contains(entry.product.categoryId)) {
            return false;
          }
          if (_selectedPersonIds.isNotEmpty &&
              !_selectedPersonIds.contains(entry.movement.personId)) {
            return false;
          }
          if (_selectedTypes.isNotEmpty &&
              !_selectedTypes.contains(entry.movement.type)) {
            return false;
          }
          if (!_matchesSessionFilter(
            entry.movement.sessionId,
            entry.movement.shiftId,
            shiftSessionById,
          )) {
            return false;
          }
          if (query.isNotEmpty) {
            return ProductSkuGenerator.matchesSearchTokens(query, [
              entry.product.sku,
              entry.productDisplayName,
              entry.categoryName,
              entry.movement.note,
              entry.person?.name,
              entry.person?.alias,
            ]);
          }
          return true;
        })
        .toList(growable: false);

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
              onRemoveSession: _removeSession,
              filterWithoutSession: _filterWithoutSession,
              onRemoveWithoutSession: () =>
                  setState(() => _filterWithoutSession = false),
              selectedTypes: _selectedTypes,
              onRemoveType: (t) => setState(() => _selectedTypes.remove(t)),
              selectedCategoryIds: _selectedCategoryIds,
              categories: widget.categories,
              onRemoveCategory: (id) =>
                  setState(() => _selectedCategoryIds.remove(id)),
              selectedPersonIds: _selectedPersonIds,
              people: widget.people,
              onRemovePerson: (id) =>
                  setState(() => _selectedPersonIds.remove(id)),
              timezoneId: widget.timezoneId,
            ),
            onClearFilters: _clearFilters,
            searchBar: SmartSearchBar(
              controller: _searchController,
              labelText: 'Buscar en bitácora',
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            filterAnchor: AdaptiveFilterAnchor(
              activeCount: _activeFilterCount,
              sheetTitle: 'Filtrar bitácora',
              contentBuilder: (filterContext, close) {
                return _buildFilterPanel(
                  filteredCount: filtered.length,
                  onClose: close,
                );
              },
            ),
          ),
          const SizedBox(height: AppInsets.md),
          if (filtered.isEmpty)
            GenericEmptyState(
              icon: Icons.receipt_long_outlined,
              title: widget.entries.isEmpty
                  ? 'Sin movimientos registrados'
                  : 'Sin resultados',
              subtitle: widget.entries.isEmpty
                  ? 'Todos los movimientos de este punto aparecerán aquí ordenados por fecha.'
                  : 'Ajusta o limpia los filtros de la bitácora.',
              actionLabel: widget.entries.isEmpty ? null : 'Limpiar filtros',
              onAction: widget.entries.isEmpty
                  ? null
                  : () => _clearFilters(includeSearch: true),
            )
          else if (context.isCompact)
            for (final entry in filtered) ...[
              _buildMobileCard(context, entry),
              const SizedBox(height: AppInsets.sm),
            ]
          else
            AppDataTableCard(
              columnSpacing: AppInsets.lg,
              columns: const [
                DataColumn(label: Text('Fecha')),
                DataColumn(label: Text('Tipo')),
                DataColumn(label: Text('Producto')),
                DataColumn(label: Text('Zona')),
                DataColumn(label: Text('Cantidad'), numeric: true),
                DataColumn(label: Text('Personal')),
                DataColumn(label: Text('Monto / Costo'), numeric: true),
                DataColumn(label: Text('Nota')),
              ],
              rows: filtered
                  .map((entry) {
                    final m = entry.movement;
                    final qty = m.quantity.format(
                      allowDecimals: entry.product.allowDecimals,
                    );
                    final zone = m.zone == StockZone.warehouse
                        ? 'Bodega'
                        : 'Venta';
                    final costText = m.totalCost == null
                        ? '—'
                        : m.totalCost!.format();
                    final noteText =
                        (m.note != null && m.note!.trim().isNotEmpty)
                        ? m.note!.trim()
                        : '—';

                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            Formatters.formatDateTime(m.createdAt),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        DataCell(
                          Text(ReportExporter.movementTypeLabel(m.type)),
                        ),
                        DataCell(
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: AppInsets.sm,
                            ),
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
                        DataCell(Text(zone)),
                        DataCell(
                          Text(
                            '$qty ${entry.product.baseUnit}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        DataCell(Text(entry.person?.displayName ?? '—')),
                        DataCell(
                          Text(
                            costText,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: m.totalCost != null
                                  ? FontWeight.w600
                                  : null,
                              color: m.totalCost == null
                                  ? colors.onSurfaceVariant
                                  : null,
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
            ),
        ],
      ),
    );
  }

  Widget _buildMobileCard(BuildContext context, MovementLogEntry entry) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final m = entry.movement;
    final qty = m.quantity.format(allowDecimals: entry.product.allowDecimals);
    final zone = m.zone == StockZone.warehouse ? 'Bodega' : 'Venta';
    final typeLabel = ReportExporter.movementTypeLabel(m.type);
    final dateLabel = Formatters.formatDateTime(m.createdAt);
    final qtyLabel = '$qty ${entry.product.baseUnit}';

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
          ReportDetailEntry(label: 'Zona', value: zone),
          ReportDetailEntry(label: 'Fecha', value: dateLabel),
          if (widget.workSessions.isNotEmpty)
            ReportDetailEntry(
              label: 'Sesión',
              value: _sessionLabelFor(m.sessionId),
            ),
          if (entry.person != null)
            ReportDetailEntry(
              label: 'Personal',
              value: entry.person!.displayName,
            ),
          if (m.totalCost != null)
            ReportDetailEntry(label: 'Costo', value: m.totalCost!.format()),
          if (m.note != null && m.note!.isNotEmpty)
            ReportDetailEntry(label: 'Nota', value: m.note!),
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
                  '$typeLabel · $zone · $dateLabel',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppInsets.sm),
          Text(
            qtyLabel,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  String _sessionLabelFor(String? sessionId) {
    if (sessionId == null) return 'Sin sesión';
    for (final session in widget.workSessions) {
      if (session.id == sessionId) {
        return formatWorkSessionLabel(session, timezoneId: widget.timezoneId);
      }
    }
    return 'Sesión #$sessionId';
  }

  Widget _buildFilterPanel({
    required int filteredCount,
    required VoidCallback onClose,
  }) {
    return MovementLogFilterPanel(
      entries: widget.entries,
      categories: widget.categories,
      people: widget.people,
      workSessions: widget.workSessions,
      workShifts: widget.workShifts,
      timezoneId: widget.timezoneId,
      filteredCount: filteredCount,
      dayFilter: _dayFilter,
      selectedTypes: _selectedTypes,
      selectedCategoryIds: _selectedCategoryIds,
      selectedPersonIds: _selectedPersonIds,
      selectedSessionIds: _selectedSessionIds,
      selectedShiftIds: _selectedShiftIds,
      filterWithoutSession: _filterWithoutSession,
      onDayFilterChanged: (next) => setState(() => _dayFilter = next),
      onToggleType: (type) => setState(() {
        if (!_selectedTypes.remove(type)) _selectedTypes.add(type);
      }),
      onClearTypes: () => setState(_selectedTypes.clear),
      onToggleCategory: (id) => setState(() {
        if (!_selectedCategoryIds.remove(id)) _selectedCategoryIds.add(id);
      }),
      onClearCategories: () => setState(_selectedCategoryIds.clear),
      onTogglePerson: (id) => setState(() {
        if (!_selectedPersonIds.remove(id)) _selectedPersonIds.add(id);
      }),
      onClearPeople: () => setState(_selectedPersonIds.clear),
      onToggleSession: (id) => _selectedSessionIds.contains(id)
          ? _removeSession(id)
          : setState(() => _selectedSessionIds.add(id)),
      onToggleShift: (shiftId, sessionId) => setState(() {
        _selectedSessionIds.add(sessionId);
        if (!_selectedShiftIds.remove(shiftId)) {
          _selectedShiftIds.add(shiftId);
        }
      }),
      onToggleWithoutSession: () =>
          setState(() => _filterWithoutSession = !_filterWithoutSession),
      onClearSessions: () => setState(() {
        _selectedSessionIds.clear();
        _selectedShiftIds.clear();
        _filterWithoutSession = false;
      }),
      onClearAll: _clearFilters,
      onClose: onClose,
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/responsive.dart';
import '../../../catalogs/domain/entities/category.dart';
import '../../../catalogs/domain/entities/person.dart';
import '../../../catalogs/domain/utils/product_sku_generator.dart';
import '../../../inventory/domain/entities/movement_type.dart';
import '../../../inventory/domain/entities/stock_zone.dart';
import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../domain/entities/movement_log_entry.dart';
import '../../domain/utils/report_exporter.dart';
import 'movement_log_filter_panel.dart';
import 'report_detail_page.dart';

/// Pestaña de Bitácora con filtros combinables y exportación CSV.
class MovementLogTab extends StatefulWidget {
  const MovementLogTab({
    super.key,
    required this.entries,
    required this.categories,
    required this.people,
    this.workSessions = const [],
    this.timezoneId,
    required this.servicePointName,
  });

  final List<MovementLogEntry> entries;
  final List<Category> categories;
  final List<Person> people;
  final List<WorkSession> workSessions;
  final String? timezoneId;
  final String servicePointName;

  @override
  State<MovementLogTab> createState() => _MovementLogTabState();
}

class _MovementLogTabState extends State<MovementLogTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';
  final Set<int> _selectedCategoryIds = {};
  final Set<int> _selectedPersonIds = {};
  final Set<MovementType> _selectedTypes = {};
  final Set<int> _selectedSessionIds = {};
  bool _filterWithoutSession = false;
  bool _includeVoided = true;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount =>
      _selectedCategoryIds.length +
      _selectedPersonIds.length +
      _selectedTypes.length +
      _selectedSessionIds.length +
      (_filterWithoutSession ? 1 : 0) +
      (!_includeVoided ? 1 : 0);

  bool _matchesSessionFilter(int? sessionId) {
    if (_selectedSessionIds.isEmpty && !_filterWithoutSession) return true;
    if (sessionId == null) return _filterWithoutSession;
    return _selectedSessionIds.contains(sessionId);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _searchQuery.trim().toLowerCase();

    final filtered = widget.entries
        .where((entry) {
          if (!_includeVoided && entry.movement.isVoided) return false;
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
          if (!_matchesSessionFilter(entry.movement.sessionId)) {
            return false;
          }
          if (query.isNotEmpty) {
            return ProductSkuGenerator.matchesSearchTokens(query, [
              entry.product.sku,
              entry.product.name,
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
      padding: EdgeInsets.all(context.pagePadding),
      child: ListView(
        padding: const EdgeInsets.only(bottom: AppInsets.xl),
        children: [
          AppListToolbar(
            count: filtered.length,
            countLabel: filtered.length == 1 ? 'movimiento' : 'movimientos',
            showCounter: !context.isCompact,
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
                  : () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                        _selectedCategoryIds.clear();
                        _selectedPersonIds.clear();
                        _selectedTypes.clear();
                        _selectedSessionIds.clear();
                        _filterWithoutSession = false;
                        _includeVoided = true;
                      });
                    },
            )
          else if (context.isCompact)
            for (final entry in filtered) ...[
              _buildMobileCard(context, entry),
              const SizedBox(height: AppInsets.sm),
            ]
          else
            AppDataTableCard(
              columnSpacing: AppInsets.xl,
              columns: const [
                DataColumn(label: Text('Fecha')),
                DataColumn(label: Text('Tipo')),
                DataColumn(label: Text('Producto')),
                DataColumn(label: Text('Zona')),
                DataColumn(label: Text('Cantidad'), numeric: true),
                DataColumn(label: Text('Personal')),
                DataColumn(label: Text('Costo / Nota')),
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
                    final details = <String>[
                      if (m.totalCost != null) m.totalCost!.format(),
                      if (m.note != null && m.note!.isNotEmpty) m.note!,
                      if (m.isVoided) 'Anulado',
                    ];
                    final strikeStyle = m.isVoided
                        ? const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          )
                        : null;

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
                          Text(
                            ReportExporter.movementTypeLabel(m.type),
                            style: strikeStyle,
                          ),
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
                          Text(details.isEmpty ? '—' : details.join(' · ')),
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
        title: entry.product.name,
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
          ReportDetailEntry(
            label: 'Estado',
            value: m.isVoided ? 'Anulado' : 'Activo',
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
                  entry.product.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    decoration: m.isVoided ? TextDecoration.lineThrough : null,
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
              decoration: m.isVoided ? TextDecoration.lineThrough : null,
            ),
          ),
        ],
      ),
    );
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

  Widget _buildFilterPanel({
    required int filteredCount,
    required VoidCallback onClose,
  }) {
    return MovementLogFilterPanel(
      entries: widget.entries,
      categories: widget.categories,
      people: widget.people,
      workSessions: widget.workSessions,
      timezoneId: widget.timezoneId,
      filteredCount: filteredCount,
      includeVoided: _includeVoided,
      selectedTypes: _selectedTypes,
      selectedCategoryIds: _selectedCategoryIds,
      selectedPersonIds: _selectedPersonIds,
      selectedSessionIds: _selectedSessionIds,
      filterWithoutSession: _filterWithoutSession,
      onIncludeVoidedChanged: (v) => setState(() => _includeVoided = v),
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
      onToggleSession: (id) => setState(() {
        if (!_selectedSessionIds.remove(id)) _selectedSessionIds.add(id);
      }),
      onToggleWithoutSession: () =>
          setState(() => _filterWithoutSession = !_filterWithoutSession),
      onClearSessions: () => setState(() {
        _selectedSessionIds.clear();
        _filterWithoutSession = false;
      }),
      onClearAll: () => setState(() {
        _selectedCategoryIds.clear();
        _selectedPersonIds.clear();
        _selectedTypes.clear();
        _selectedSessionIds.clear();
        _filterWithoutSession = false;
        _includeVoided = true;
      }),
      onClose: onClose,
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/adaptive_filter_anchor.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/presentation/widgets/app_data_list_card.dart';
import '../../../../../core/presentation/widgets/app_data_table_card.dart';
import '../../../../../core/presentation/widgets/app_list_toolbar.dart';
import '../../../../../core/presentation/widgets/generic_empty_state.dart';
import '../../../../../core/presentation/widgets/smart_search_bar.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/responsive.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../../inventory/domain/utils/product_sku_generator.dart';
import '../../../../service_points/domain/entities/work_session.dart';
import '../../../../service_points/domain/entities/work_shift.dart';
import '../../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../../domain/entities/person_consumption_summary.dart';
import '../report_active_filter_chips.dart';

/// Pestaña de Consumo por Personal en formato tabla a ancho completo.
class PersonConsumptionTab extends StatefulWidget {
  const PersonConsumptionTab({
    super.key,
    required this.summaries,
    this.people = const [],
    this.workSessions = const [],
    this.workShifts = const [],
    this.selectedSessionFilter = const WorkSessionFilter.all(),
    this.onSessionFilterChanged,
    this.timezoneId,
  });

  final List<PersonConsumptionSummary> summaries;
  final List<Person> people;
  final List<WorkSession> workSessions;
  final List<WorkShift> workShifts;
  final WorkSessionFilter selectedSessionFilter;
  final ValueChanged<WorkSessionFilter>? onSessionFilterChanged;
  final String? timezoneId;

  @override
  State<PersonConsumptionTab> createState() => _PersonConsumptionTabState();
}

class _PersonConsumptionTabState extends State<PersonConsumptionTab> {
  final _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final query = _searchQuery.trim();

    final rows = <({Person person, PersonConsumptionItem item})>[];
    for (final summary in widget.summaries) {
      for (final item in summary.items) {
        if (query.isEmpty ||
            ProductSkuGenerator.matchesSearchTokens(query, [
              summary.person.name,
              summary.person.alias,
              item.product.sku,
              item.product.name,
            ])) {
          rows.add((person: summary.person, item: item));
        }
      }
    }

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
            activeFilters: widget.onSessionFilterChanged == null
                ? const []
                : buildReportActiveFilterChips(
                    selectedSessionIds: widget.selectedSessionFilter.sessionIds,
                    workSessions: widget.workSessions,
                    onRemoveSession: (id) {
                      final next = Set<String>.from(
                        widget.selectedSessionFilter.sessionIds,
                      )..remove(id);
                      final shiftIds = widget.workShifts
                          .where((s) => s.sessionId == id)
                          .map((s) => s.id);
                      final nextShifts = Set<String>.from(
                        widget.selectedSessionFilter.shiftIds,
                      )..removeAll(shiftIds);
                      widget.onSessionFilterChanged!(
                        WorkSessionFilter.selection(
                          sessionIds: next,
                          shiftIds: nextShifts,
                          includeWithoutSession: widget
                              .selectedSessionFilter
                              .includeWithoutSession,
                        ),
                      );
                    },
                    filterWithoutSession:
                        widget.selectedSessionFilter.includeWithoutSession,
                    onRemoveWithoutSession: () =>
                        widget.onSessionFilterChanged!(
                          WorkSessionFilter.selection(
                            sessionIds: widget.selectedSessionFilter.sessionIds,
                            shiftIds: widget.selectedSessionFilter.shiftIds,
                            includeWithoutSession: false,
                          ),
                        ),
                    timezoneId: widget.timezoneId,
                  ),
            onClearFilters: widget.onSessionFilterChanged == null
                ? null
                : () => widget.onSessionFilterChanged!(
                    const WorkSessionFilter.all(),
                  ),
            searchBar: SmartSearchBar(
              controller: _searchController,
              labelText: 'Buscar por persona, SKU o producto',
              onChanged: (value) => setState(() => _searchQuery = value),
            ),
            filterAnchor:
                widget.onSessionFilterChanged != null &&
                    widget.workSessions.isNotEmpty
                ? AdaptiveFilterAnchor(
                    activeCount: widget.selectedSessionFilter.isActive ? 1 : 0,
                    sheetTitle: 'Filtrar consumos',
                    contentBuilder: (filterContext, close) {
                      var localFilter = widget.selectedSessionFilter;
                      return StatefulBuilder(
                        builder: (context, setPanelState) =>
                            AppFilterPanelFrame(
                              title: 'Filtros',
                              activeCount: localFilter.isActive ? 1 : 0,
                              filteredCount: rows.length,
                              totalCount: rows.length,
                              onClearAll: () {
                                const cleared = WorkSessionFilter.all();
                                widget.onSessionFilterChanged!(cleared);
                                setPanelState(() => localFilter = cleared);
                              },
                              onClose: close,
                              children: [
                                WorkSessionFilterSection(
                                  sessions: widget.workSessions,
                                  shifts: widget.workShifts,
                                  personNamesById: {
                                    for (final p in widget.people)
                                      p.id: p.displayName,
                                  },
                                  selected: localFilter,
                                  timezoneId: widget.timezoneId,
                                  onChanged: (next) {
                                    widget.onSessionFilterChanged!(next);
                                    setPanelState(() => localFilter = next);
                                  },
                                ),
                              ],
                            ),
                      );
                    },
                  )
                : null,
          ),
          const SizedBox(height: AppInsets.md),
          if (rows.isEmpty)
            GenericEmptyState(
              icon: Icons.people_outline_rounded,
              title: widget.summaries.isEmpty
                  ? 'Sin consumos de personal'
                  : 'Sin resultados',
              subtitle: widget.summaries.isEmpty
                  ? 'Cuando registres movimientos de Uso interno asignados a una persona aparecerán aquí.'
                  : 'Ninguna persona o producto coincide con tu búsqueda.',
            )
          else if (context.isCompact)
            for (final entry in rows) ...[
              _buildMobileCard(context, entry.person, entry.item),
              const SizedBox(height: AppInsets.sm),
            ]
          else
            AppDataTableCard(
              columnSpacing: AppInsets.xl,
              columns: const [
                DataColumn(label: Text('Personal')),
                DataColumn(label: Text('SKU')),
                DataColumn(label: Text('Producto')),
                DataColumn(label: Text('Cantidad'), numeric: true),
              ],
              rows: rows
                  .map((entry) {
                    final person = entry.person;
                    final item = entry.item;
                    final product = item.product;
                    return DataRow(
                      cells: [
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
                                  person.displayName,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if (person.hasAlias)
                                  Text(
                                    person.name,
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
                            product.sku.isNotEmpty ? product.sku : '—',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                        DataCell(Text(product.name)),
                        DataCell(
                          Text(
                            '${item.quantity.format(allowDecimals: product.allowDecimals)} ${product.baseUnit}',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              fontWeight: FontWeight.w600,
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

  Widget _buildMobileCard(
    BuildContext context,
    Person person,
    PersonConsumptionItem item,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final product = item.product;

    return AppDataListCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  person.displayName,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppInsets.xs),
                Text(
                  product.sku.isNotEmpty
                      ? '${product.sku} · ${product.name}'
                      : product.name,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppInsets.sm),
          Text(
            '${item.quantity.format(allowDecimals: product.allowDecimals)} ${product.baseUnit}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

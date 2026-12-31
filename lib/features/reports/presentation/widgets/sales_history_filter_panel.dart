import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/app_date_filter_section.dart';
import '../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/day_filter.dart';
import '../../../catalogs/domain/entities/category.dart';
import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/presentation/widgets/work_session_filter_section.dart';

enum _SalesHistoryAccordion { sessions, categories }

/// Panel de filtros combinables para `Reportes › Ventas` (fecha de un solo día,
/// sesiones de trabajo, estado de anuladas y categorías).
class SalesHistoryFilterPanel extends StatefulWidget {
  const SalesHistoryFilterPanel({
    super.key,
    required this.dayFilter,
    required this.visibleSessions,
    required this.selectedSessionIds,
    required this.filterWithoutSession,
    required this.countBySessionId,
    required this.withoutSessionCount,
    required this.categories,
    required this.selectedCategoryIds,
    required this.countByCategory,
    required this.includeVoided,
    required this.filteredCount,
    required this.totalCount,
    this.timezoneId,
    required this.onDayFilterChanged,
    required this.onToggleSession,
    required this.onToggleWithoutSession,
    required this.onClearSessions,
    required this.onToggleCategory,
    required this.onClearCategories,
    required this.onIncludeVoidedChanged,
    required this.onClearAll,
    required this.onClose,
  });

  final DayFilter dayFilter;
  final List<WorkSession> visibleSessions;
  final Set<int> selectedSessionIds;
  final bool filterWithoutSession;
  final Map<int, int> countBySessionId;
  final int withoutSessionCount;
  final List<Category> categories;
  final Set<int> selectedCategoryIds;
  final Map<int, int> countByCategory;
  final bool includeVoided;
  final int filteredCount;
  final int totalCount;
  final String? timezoneId;
  final ValueChanged<DayFilter> onDayFilterChanged;
  final ValueChanged<int> onToggleSession;
  final VoidCallback onToggleWithoutSession;
  final VoidCallback onClearSessions;
  final ValueChanged<int> onToggleCategory;
  final VoidCallback onClearCategories;
  final ValueChanged<bool> onIncludeVoidedChanged;
  final VoidCallback onClearAll;
  final VoidCallback onClose;

  @override
  State<SalesHistoryFilterPanel> createState() =>
      _SalesHistoryFilterPanelState();
}

class _SalesHistoryFilterPanelState extends State<SalesHistoryFilterPanel> {
  late DayFilter _localDayFilter = widget.dayFilter;
  late Set<int> _localSessionIds = Set<int>.from(widget.selectedSessionIds);
  late bool _localWithoutSession = widget.filterWithoutSession;
  late Set<int> _localCategoryIds = Set<int>.from(widget.selectedCategoryIds);
  late bool _localIncludeVoided = widget.includeVoided;
  _SalesHistoryAccordion? _expanded;

  @override
  void didUpdateWidget(covariant SalesHistoryFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _localDayFilter = widget.dayFilter;
    _localSessionIds = Set<int>.from(widget.selectedSessionIds);
    _localWithoutSession = widget.filterWithoutSession;
    _localCategoryIds = Set<int>.from(widget.selectedCategoryIds);
    _localIncludeVoided = widget.includeVoided;
  }

  void _toggleAccordion(_SalesHistoryAccordion section) {
    setState(() {
      _expanded = _expanded == section ? null : section;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionCount =
        _localSessionIds.length + (_localWithoutSession ? 1 : 0);
    final localActiveCount =
        (_localDayFilter.isActive ? 1 : 0) +
        sessionCount +
        _localCategoryIds.length +
        (_localIncludeVoided ? 1 : 0);
    final showSessionsSection =
        widget.visibleSessions.isNotEmpty || widget.withoutSessionCount > 0;

    return AppFilterPanelFrame(
      title: 'Filtros',
      activeCount: localActiveCount,
      filteredCount: widget.filteredCount,
      totalCount: widget.totalCount,
      onClearAll: () {
        widget.onClearAll();
        setState(() {
          _localDayFilter = const DayFilter.all();
          _localSessionIds.clear();
          _localWithoutSession = false;
          _localCategoryIds.clear();
          _localIncludeVoided = false;
        });
      },
      onClose: widget.onClose,
      children: [
        AppDateFilterSection(
          selected: _localDayFilter,
          timezoneId: widget.timezoneId,
          onChanged: (next) {
            widget.onDayFilterChanged(next);
            setState(() => _localDayFilter = next);
          },
        ),
        const SizedBox(height: AppInsets.md),
        const AppFilterSectionLabel(label: 'ESTADO'),
        const SizedBox(height: AppInsets.xs),
        AppFilterSegmentedBar<bool>(
          selected: _localIncludeVoided,
          options: const [(false, 'Solo vigentes'), (true, 'Incluir anuladas')],
          onChanged: (value) {
            widget.onIncludeVoidedChanged(value);
            setState(() => _localIncludeVoided = value);
          },
        ),
        if (showSessionsSection) ...[
          const SizedBox(height: AppInsets.md),
          AppFilterAccordionSection(
            title: 'SESIÓN DE TRABAJO',
            isExpanded: _expanded == _SalesHistoryAccordion.sessions,
            selectedCount: sessionCount,
            actionLabel: sessionCount > 0 ? 'Todas' : null,
            onAction: () {
              widget.onClearSessions();
              setState(() {
                _localSessionIds.clear();
                _localWithoutSession = false;
              });
            },
            onToggle: () => _toggleAccordion(_SalesHistoryAccordion.sessions),
            children: [
              if (widget.withoutSessionCount > 0 || _localWithoutSession)
                AppFilterCheckRow(
                  icon: Icons.event_busy_outlined,
                  label: 'Sin sesión',
                  count: widget.withoutSessionCount,
                  checked: _localWithoutSession,
                  onTap: () {
                    widget.onToggleWithoutSession();
                    setState(
                      () => _localWithoutSession = !_localWithoutSession,
                    );
                  },
                ),
              for (final session in widget.visibleSessions)
                AppFilterCheckRow(
                  icon: session.isOpen
                      ? Icons.play_circle_outline_rounded
                      : Icons.history_toggle_off_rounded,
                  label: formatWorkSessionLabel(
                    session,
                    timezoneId: widget.timezoneId,
                  ),
                  count: widget.countBySessionId[session.id] ?? 0,
                  checked: _localSessionIds.contains(session.id),
                  onTap: () {
                    widget.onToggleSession(session.id);
                    setState(() {
                      if (!_localSessionIds.remove(session.id)) {
                        _localSessionIds.add(session.id);
                      }
                    });
                  },
                ),
            ],
          ),
        ],
        if (widget.categories.isNotEmpty) ...[
          const SizedBox(height: AppInsets.sm),
          AppFilterAccordionSection(
            title: 'CATEGORÍA',
            isExpanded: _expanded == _SalesHistoryAccordion.categories,
            selectedCount: _localCategoryIds.length,
            actionLabel: _localCategoryIds.isNotEmpty ? 'Todas' : null,
            onAction: () {
              widget.onClearCategories();
              setState(_localCategoryIds.clear);
            },
            onToggle: () => _toggleAccordion(_SalesHistoryAccordion.categories),
            children: [
              for (final cat in widget.categories)
                AppFilterCheckRow(
                  label: cat.name,
                  count: widget.countByCategory[cat.id] ?? 0,
                  checked: _localCategoryIds.contains(cat.id),
                  onTap: () {
                    widget.onToggleCategory(cat.id);
                    setState(() {
                      if (!_localCategoryIds.remove(cat.id)) {
                        _localCategoryIds.add(cat.id);
                      }
                    });
                  },
                ),
            ],
          ),
        ],
      ],
    );
  }
}

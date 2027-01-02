import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/app_date_filter_section.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/day_filter.dart';
import '../../../../inventory/domain/entities/category.dart';
import '../../../../service_points/domain/entities/work_session.dart';
import '../../../../service_points/domain/entities/work_shift.dart';
import '../../../../service_points/presentation/widgets/work_session_filter_section.dart';

enum _SalesHistoryAccordion { sessions, categories }

/// Panel de filtros combinables para `Reportes › Ventas` (fecha de un solo día,
/// sesiones de trabajo, estado de anuladas y categorías).
class SalesHistoryFilterPanel extends StatefulWidget {
  const SalesHistoryFilterPanel({
    super.key,
    required this.dayFilter,
    required this.visibleSessions,
    this.workShifts = const [],
    this.personNamesById = const {},
    required this.selectedSessionIds,
    this.selectedShiftIds = const {},
    required this.filterWithoutSession,
    required this.countBySessionId,
    this.countByShiftId = const {},
    required this.withoutSessionCount,
    required this.categories,
    required this.selectedCategoryIds,
    required this.countByCategory,
    required this.filteredCount,
    required this.totalCount,
    this.timezoneId,
    required this.onDayFilterChanged,
    required this.onToggleSession,
    this.onToggleShift,
    required this.onToggleWithoutSession,
    required this.onClearSessions,
    required this.onToggleCategory,
    required this.onClearCategories,
    required this.onClearAll,
    required this.onClose,
  });

  final DayFilter dayFilter;
  final List<WorkSession> visibleSessions;
  final List<WorkShift> workShifts;
  final Map<String, String> personNamesById;
  final Set<String> selectedSessionIds;
  final Set<String> selectedShiftIds;
  final bool filterWithoutSession;
  final Map<String, int> countBySessionId;
  final Map<String, int> countByShiftId;
  final int withoutSessionCount;
  final List<Category> categories;
  final Set<String> selectedCategoryIds;
  final Map<String, int> countByCategory;
  final int filteredCount;
  final int totalCount;
  final String? timezoneId;
  final ValueChanged<DayFilter> onDayFilterChanged;
  final ValueChanged<String> onToggleSession;
  final void Function(String shiftId, String sessionId)? onToggleShift;
  final VoidCallback onToggleWithoutSession;
  final VoidCallback onClearSessions;
  final ValueChanged<String> onToggleCategory;
  final VoidCallback onClearCategories;
  final VoidCallback onClearAll;
  final VoidCallback onClose;

  @override
  State<SalesHistoryFilterPanel> createState() =>
      _SalesHistoryFilterPanelState();
}

class _SalesHistoryFilterPanelState extends State<SalesHistoryFilterPanel> {
  late DayFilter _localDayFilter = widget.dayFilter;
  late Set<String> _localSessionIds = Set<String>.from(
    widget.selectedSessionIds,
  );
  late Set<String> _localShiftIds = Set<String>.from(widget.selectedShiftIds);
  late bool _localWithoutSession = widget.filterWithoutSession;
  late Set<String> _localCategoryIds = Set<String>.from(
    widget.selectedCategoryIds,
  );
  _SalesHistoryAccordion? _expanded;

  @override
  void didUpdateWidget(covariant SalesHistoryFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _localDayFilter = widget.dayFilter;
    _localSessionIds = Set<String>.from(widget.selectedSessionIds);
    _localShiftIds = Set<String>.from(widget.selectedShiftIds);
    _localWithoutSession = widget.filterWithoutSession;
    _localCategoryIds = Set<String>.from(widget.selectedCategoryIds);
  }

  void _toggleAccordion(_SalesHistoryAccordion section) {
    setState(() {
      _expanded = _expanded == section ? null : section;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionCount =
        _localSessionIds.length +
        _localShiftIds.length +
        (_localWithoutSession ? 1 : 0);
    final localActiveCount =
        (_localDayFilter.isActive ? 1 : 0) +
        sessionCount +
        _localCategoryIds.length;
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
          _localShiftIds.clear();
          _localWithoutSession = false;
          _localCategoryIds.clear();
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
                _localShiftIds.clear();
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
              ...buildSessionAndShiftFilterRows(
                sessions: widget.visibleSessions,
                shifts: widget.workShifts,
                selectedSessionIds: _localSessionIds,
                selectedShiftIds: _localShiftIds,
                countBySessionId: widget.countBySessionId,
                countByShiftId: widget.countByShiftId,
                personNamesById: widget.personNamesById,
                timezoneId: widget.timezoneId,
                onToggleSession: (sessionId) {
                  widget.onToggleSession(sessionId);
                  setState(() {
                    if (!_localSessionIds.remove(sessionId)) {
                      _localSessionIds.add(sessionId);
                    } else {
                      final shiftIds = widget.workShifts
                          .where((s) => s.sessionId == sessionId)
                          .map((s) => s.id);
                      _localShiftIds.removeAll(shiftIds);
                    }
                  });
                },
                onToggleShift: (shiftId, sessionId) {
                  widget.onToggleShift?.call(shiftId, sessionId);
                  setState(() {
                    _localSessionIds.add(sessionId);
                    if (!_localShiftIds.remove(shiftId)) {
                      _localShiftIds.add(shiftId);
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

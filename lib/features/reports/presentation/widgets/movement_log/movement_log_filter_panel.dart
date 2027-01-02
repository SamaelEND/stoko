import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/popovers/app_date_filter_section.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/day_filter.dart';
import '../../../../inventory/domain/entities/category.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../../inventory/domain/entities/movement_type.dart';
import '../../../../service_points/domain/entities/work_session.dart';
import '../../../../service_points/domain/entities/work_shift.dart';
import '../../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../../domain/entities/movement_log_entry.dart';
import '../../../domain/utils/report_exporter.dart';

enum _LogFilterAccordion { sessions, types, categories, people }

/// Panel de filtros combinables con acordeón exclusivo y selección múltiple
/// para la pestaña de Bitácora. Ningún acordeón inicia expandido y el estado
/// de apertura persiste mientras el usuario marca varias opciones.
class MovementLogFilterPanel extends StatefulWidget {
  const MovementLogFilterPanel({
    super.key,
    required this.entries,
    required this.categories,
    required this.people,
    required this.workSessions,
    this.workShifts = const [],
    required this.timezoneId,
    required this.filteredCount,
    required this.dayFilter,
    required this.selectedTypes,
    required this.selectedCategoryIds,
    required this.selectedPersonIds,
    required this.selectedSessionIds,
    this.selectedShiftIds = const {},
    required this.filterWithoutSession,
    required this.onDayFilterChanged,
    required this.onToggleType,
    required this.onClearTypes,
    required this.onToggleCategory,
    required this.onClearCategories,
    required this.onTogglePerson,
    required this.onClearPeople,
    required this.onToggleSession,
    this.onToggleShift,
    required this.onToggleWithoutSession,
    required this.onClearSessions,
    required this.onClearAll,
    required this.onClose,
  });

  final List<MovementLogEntry> entries;
  final List<Category> categories;
  final List<Person> people;
  final List<WorkSession> workSessions;
  final List<WorkShift> workShifts;
  final String? timezoneId;
  final int filteredCount;
  final DayFilter dayFilter;
  final Set<MovementType> selectedTypes;
  final Set<String> selectedCategoryIds;
  final Set<String> selectedPersonIds;
  final Set<String> selectedSessionIds;
  final Set<String> selectedShiftIds;
  final bool filterWithoutSession;
  final ValueChanged<DayFilter> onDayFilterChanged;
  final ValueChanged<MovementType> onToggleType;
  final VoidCallback onClearTypes;
  final ValueChanged<String> onToggleCategory;
  final VoidCallback onClearCategories;
  final ValueChanged<String> onTogglePerson;
  final VoidCallback onClearPeople;
  final ValueChanged<String> onToggleSession;
  final void Function(String shiftId, String sessionId)? onToggleShift;
  final VoidCallback onToggleWithoutSession;
  final VoidCallback onClearSessions;
  final VoidCallback onClearAll;
  final VoidCallback onClose;

  @override
  State<MovementLogFilterPanel> createState() => _MovementLogFilterPanelState();
}

class _MovementLogFilterPanelState extends State<MovementLogFilterPanel> {
  late DayFilter _localDayFilter = widget.dayFilter;
  late Set<MovementType> _localTypes = Set<MovementType>.from(
    widget.selectedTypes,
  );
  late Set<String> _localCategoryIds = Set<String>.from(
    widget.selectedCategoryIds,
  );
  late Set<String> _localPersonIds = Set<String>.from(widget.selectedPersonIds);
  late Set<String> _localSessionIds = Set<String>.from(
    widget.selectedSessionIds,
  );
  late Set<String> _localShiftIds = Set<String>.from(widget.selectedShiftIds);
  late bool _localWithoutSession = widget.filterWithoutSession;

  // Ningún acordeón inicia abierto; solo el usuario controla apertura/cierre.
  _LogFilterAccordion? _expanded;

  @override
  void didUpdateWidget(covariant MovementLogFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _localDayFilter = widget.dayFilter;
    _localTypes = Set<MovementType>.from(widget.selectedTypes);
    _localCategoryIds = Set<String>.from(widget.selectedCategoryIds);
    _localPersonIds = Set<String>.from(widget.selectedPersonIds);
    _localSessionIds = Set<String>.from(widget.selectedSessionIds);
    _localShiftIds = Set<String>.from(widget.selectedShiftIds);
    _localWithoutSession = widget.filterWithoutSession;
  }

  void _toggleAccordion(_LogFilterAccordion key) {
    setState(() {
      _expanded = _expanded == key ? null : key;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionsById = <String, WorkSession>{
      for (final s in widget.workSessions) s.id: s,
    };
    DateTime businessDateFor(MovementLogEntry entry) {
      final sid = entry.movement.sessionId;
      if (sid != null) {
        final session = sessionsById[sid];
        if (session != null) return session.openedAt;
      }
      return entry.movement.createdAt;
    }

    final dayEntries = _localDayFilter.isActive
        ? widget.entries
              .where(
                (e) => _localDayFilter.matches(
                  businessDateFor(e),
                  timezoneId: widget.timezoneId,
                ),
              )
              .toList(growable: false)
        : widget.entries;

    final countBySessionId = <String, int>{};
    final countByShiftId = <String, int>{};
    var withoutSessionCount = 0;
    for (final entry in dayEntries) {
      final sid = entry.movement.sessionId;
      if (sid == null) {
        withoutSessionCount++;
      } else {
        countBySessionId[sid] = (countBySessionId[sid] ?? 0) + 1;
      }
      final shid = entry.movement.shiftId;
      if (shid != null) {
        countByShiftId[shid] = (countByShiftId[shid] ?? 0) + 1;
      }
    }

    final personNamesById = <String, String>{
      for (final p in widget.people) p.id: p.displayName,
    };

    final visibleSessions = _localDayFilter.isActive
        ? widget.workSessions
              .where(
                (s) =>
                    _localSessionIds.contains(s.id) ||
                    _localDayFilter.matches(
                      s.openedAt,
                      timezoneId: widget.timezoneId,
                    ),
              )
              .toList(growable: false)
        : widget.workSessions;

    final sessionCount =
        _localSessionIds.length +
        _localShiftIds.length +
        (_localWithoutSession ? 1 : 0);
    final localActiveCount =
        (_localDayFilter.isActive ? 1 : 0) +
        _localCategoryIds.length +
        _localPersonIds.length +
        _localTypes.length +
        sessionCount;

    return AppFilterPanelFrame(
      title: 'Filtros',
      activeCount: localActiveCount,
      filteredCount: widget.filteredCount,
      totalCount: widget.entries.length,
      onClearAll: () {
        widget.onClearAll();
        setState(() {
          _localDayFilter = const DayFilter.all();
          _localCategoryIds.clear();
          _localPersonIds.clear();
          _localTypes.clear();
          _localSessionIds.clear();
          _localShiftIds.clear();
          _localWithoutSession = false;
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
        if (visibleSessions.isNotEmpty || withoutSessionCount > 0) ...[
          const SizedBox(height: AppInsets.md),
          AppFilterAccordionSection(
            title: 'SESIÓN DE TRABAJO',
            isExpanded: _expanded == _LogFilterAccordion.sessions,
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
            onToggle: () => _toggleAccordion(_LogFilterAccordion.sessions),
            children: [
              AppFilterCheckRow(
                icon: Icons.event_busy_outlined,
                label: 'Sin sesión',
                count: withoutSessionCount,
                checked: _localWithoutSession,
                onTap: () {
                  widget.onToggleWithoutSession();
                  setState(() => _localWithoutSession = !_localWithoutSession);
                },
              ),
              ...buildSessionAndShiftFilterRows(
                sessions: visibleSessions,
                shifts: widget.workShifts,
                selectedSessionIds: _localSessionIds,
                selectedShiftIds: _localShiftIds,
                countBySessionId: countBySessionId,
                countByShiftId: countByShiftId,
                personNamesById: personNamesById,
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
        const SizedBox(height: AppInsets.sm),
        AppFilterAccordionSection(
          title: 'TIPO DE MOVIMIENTO',
          isExpanded: _expanded == _LogFilterAccordion.types,
          selectedCount: _localTypes.length,
          actionLabel: _localTypes.isNotEmpty ? 'Todos' : null,
          onAction: () {
            widget.onClearTypes();
            setState(_localTypes.clear);
          },
          onToggle: () => _toggleAccordion(_LogFilterAccordion.types),
          children: [
            for (final type in MovementType.values)
              AppFilterCheckRow(
                label: ReportExporter.movementTypeLabel(type),
                count: widget.entries
                    .where((e) => e.movement.type == type)
                    .length,
                checked: _localTypes.contains(type),
                onTap: () {
                  widget.onToggleType(type);
                  setState(() {
                    if (!_localTypes.remove(type)) {
                      _localTypes.add(type);
                    }
                  });
                },
              ),
          ],
        ),
        if (widget.categories.isNotEmpty) ...[
          const SizedBox(height: AppInsets.sm),
          AppFilterAccordionSection(
            title: 'CATEGORÍA',
            isExpanded: _expanded == _LogFilterAccordion.categories,
            selectedCount: _localCategoryIds.length,
            actionLabel: _localCategoryIds.isNotEmpty ? 'Todas' : null,
            onAction: () {
              widget.onClearCategories();
              setState(_localCategoryIds.clear);
            },
            onToggle: () => _toggleAccordion(_LogFilterAccordion.categories),
            children: [
              for (final cat in widget.categories)
                AppFilterCheckRow(
                  label: cat.name,
                  count: widget.entries
                      .where((e) => e.product.categoryId == cat.id)
                      .length,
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
        if (widget.people.isNotEmpty) ...[
          const SizedBox(height: AppInsets.sm),
          AppFilterAccordionSection(
            title: 'PERSONAL',
            isExpanded: _expanded == _LogFilterAccordion.people,
            selectedCount: _localPersonIds.length,
            actionLabel: _localPersonIds.isNotEmpty ? 'Todos' : null,
            onAction: () {
              widget.onClearPeople();
              setState(_localPersonIds.clear);
            },
            onToggle: () => _toggleAccordion(_LogFilterAccordion.people),
            children: [
              for (final person in widget.people)
                AppFilterCheckRow(
                  label: person.displayName,
                  count: widget.entries
                      .where((e) => e.movement.personId == person.id)
                      .length,
                  checked: _localPersonIds.contains(person.id),
                  onTap: () {
                    widget.onTogglePerson(person.id);
                    setState(() {
                      if (!_localPersonIds.remove(person.id)) {
                        _localPersonIds.add(person.id);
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

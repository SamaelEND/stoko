import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/app_date_filter_section.dart';
import '../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/day_filter.dart';
import '../../../catalogs/domain/entities/category.dart';
import '../../../catalogs/domain/entities/person.dart';
import '../../../inventory/domain/entities/movement_type.dart';
import '../../../service_points/domain/entities/work_session.dart';
import '../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../domain/entities/movement_log_entry.dart';
import '../../domain/utils/report_exporter.dart';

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
    required this.timezoneId,
    required this.filteredCount,
    required this.dayFilter,
    required this.includeVoided,
    required this.selectedTypes,
    required this.selectedCategoryIds,
    required this.selectedPersonIds,
    required this.selectedSessionIds,
    required this.filterWithoutSession,
    required this.onDayFilterChanged,
    required this.onIncludeVoidedChanged,
    required this.onToggleType,
    required this.onClearTypes,
    required this.onToggleCategory,
    required this.onClearCategories,
    required this.onTogglePerson,
    required this.onClearPeople,
    required this.onToggleSession,
    required this.onToggleWithoutSession,
    required this.onClearSessions,
    required this.onClearAll,
    required this.onClose,
  });

  final List<MovementLogEntry> entries;
  final List<Category> categories;
  final List<Person> people;
  final List<WorkSession> workSessions;
  final String? timezoneId;
  final int filteredCount;
  final DayFilter dayFilter;
  final bool includeVoided;
  final Set<MovementType> selectedTypes;
  final Set<int> selectedCategoryIds;
  final Set<int> selectedPersonIds;
  final Set<int> selectedSessionIds;
  final bool filterWithoutSession;
  final ValueChanged<DayFilter> onDayFilterChanged;
  final ValueChanged<bool> onIncludeVoidedChanged;
  final ValueChanged<MovementType> onToggleType;
  final VoidCallback onClearTypes;
  final ValueChanged<int> onToggleCategory;
  final VoidCallback onClearCategories;
  final ValueChanged<int> onTogglePerson;
  final VoidCallback onClearPeople;
  final ValueChanged<int> onToggleSession;
  final VoidCallback onToggleWithoutSession;
  final VoidCallback onClearSessions;
  final VoidCallback onClearAll;
  final VoidCallback onClose;

  @override
  State<MovementLogFilterPanel> createState() => _MovementLogFilterPanelState();
}

class _MovementLogFilterPanelState extends State<MovementLogFilterPanel> {
  late DayFilter _localDayFilter = widget.dayFilter;
  late bool _localIncludeVoided = widget.includeVoided;
  late Set<MovementType> _localTypes = Set<MovementType>.from(
    widget.selectedTypes,
  );
  late Set<int> _localCategoryIds = Set<int>.from(widget.selectedCategoryIds);
  late Set<int> _localPersonIds = Set<int>.from(widget.selectedPersonIds);
  late Set<int> _localSessionIds = Set<int>.from(widget.selectedSessionIds);
  late bool _localWithoutSession = widget.filterWithoutSession;

  // Ningún acordeón inicia abierto; solo el usuario controla apertura/cierre.
  _LogFilterAccordion? _expanded;

  @override
  void didUpdateWidget(covariant MovementLogFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    _localDayFilter = widget.dayFilter;
    _localIncludeVoided = widget.includeVoided;
    _localTypes = Set<MovementType>.from(widget.selectedTypes);
    _localCategoryIds = Set<int>.from(widget.selectedCategoryIds);
    _localPersonIds = Set<int>.from(widget.selectedPersonIds);
    _localSessionIds = Set<int>.from(widget.selectedSessionIds);
    _localWithoutSession = widget.filterWithoutSession;
  }

  void _toggleAccordion(_LogFilterAccordion key) {
    setState(() {
      _expanded = _expanded == key ? null : key;
    });
  }

  @override
  Widget build(BuildContext context) {
    final sessionsById = <int, WorkSession>{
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

    final countBySessionId = <int, int>{};
    var withoutSessionCount = 0;
    for (final entry in dayEntries) {
      final sid = entry.movement.sessionId;
      if (sid == null) {
        withoutSessionCount++;
      } else {
        countBySessionId[sid] = (countBySessionId[sid] ?? 0) + 1;
      }
    }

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
        _localSessionIds.length + (_localWithoutSession ? 1 : 0);
    final localActiveCount =
        (_localDayFilter.isActive ? 1 : 0) +
        _localCategoryIds.length +
        _localPersonIds.length +
        _localTypes.length +
        sessionCount +
        (!_localIncludeVoided ? 1 : 0);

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
          _localWithoutSession = false;
          _localIncludeVoided = true;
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
        const AppFilterSectionLabel(label: 'ANULADOS'),
        const SizedBox(height: AppInsets.sm),
        AppFilterSegmentedBar<bool>(
          selected: _localIncludeVoided,
          options: const [(true, 'Mostrar'), (false, 'Ocultar')],
          onChanged: (value) {
            widget.onIncludeVoidedChanged(value);
            setState(() => _localIncludeVoided = value);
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
              for (final session in visibleSessions)
                AppFilterCheckRow(
                  icon: session.isOpen
                      ? Icons.play_circle_outline_rounded
                      : Icons.history_toggle_off_rounded,
                  label: formatWorkSessionLabel(
                    session,
                    timezoneId: widget.timezoneId,
                  ),
                  count: countBySessionId[session.id] ?? 0,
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

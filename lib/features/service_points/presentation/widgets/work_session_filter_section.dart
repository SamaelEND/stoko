import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/work_session.dart';
import '../../domain/entities/work_shift.dart';

/// Estado inmutable del filtro multi-selección por sesión de trabajo y sus
/// turnos internos, reutilizado en Ventas, Bitácora y Consumo por Personal.
final class WorkSessionFilter extends Equatable {
  const WorkSessionFilter.all()
    : sessionIds = const {},
      shiftIds = const {},
      includeWithoutSession = false;

  const WorkSessionFilter.withoutSession()
    : sessionIds = const {},
      shiftIds = const {},
      includeWithoutSession = true;

  WorkSessionFilter.session(String id)
    : sessionIds = {id},
      shiftIds = const {},
      includeWithoutSession = false;

  const WorkSessionFilter.selection({
    this.sessionIds = const {},
    this.shiftIds = const {},
    this.includeWithoutSession = false,
  });

  final Set<String> sessionIds;
  final Set<String> shiftIds;
  final bool includeWithoutSession;

  bool get isActive =>
      includeWithoutSession || sessionIds.isNotEmpty || shiftIds.isNotEmpty;

  bool get onlyWithoutSession =>
      includeWithoutSession && sessionIds.isEmpty && shiftIds.isEmpty;

  String? get sessionId =>
      !includeWithoutSession && shiftIds.isEmpty && sessionIds.length == 1
      ? sessionIds.first
      : null;

  bool matches(
    String? movementSessionId, {
    String? movementShiftId,
    Map<String, String> shiftSessionById = const {},
  }) {
    return matchesSessionAndShiftFilter(
      sessionId: movementSessionId,
      shiftId: movementShiftId,
      selectedSessionIds: sessionIds,
      selectedShiftIds: shiftIds,
      includeWithoutSession: includeWithoutSession,
      shiftSessionById: shiftSessionById,
    );
  }

  WorkSessionFilter toggleWithoutSession() => WorkSessionFilter.selection(
    sessionIds: sessionIds,
    shiftIds: shiftIds,
    includeWithoutSession: !includeWithoutSession,
  );

  WorkSessionFilter toggleSession(
    String id, {
    Iterable<String> sessionShiftIds = const [],
  }) {
    final nextSessions = {...sessionIds};
    final nextShifts = {...shiftIds};
    if (!nextSessions.add(id)) {
      nextSessions.remove(id);
      nextShifts.removeAll(sessionShiftIds);
    }
    return WorkSessionFilter.selection(
      sessionIds: nextSessions,
      shiftIds: nextShifts,
      includeWithoutSession: includeWithoutSession,
    );
  }

  WorkSessionFilter toggleShift(String shiftId, {required String sessionId}) {
    final nextSessions = {...sessionIds, sessionId};
    final nextShifts = {...shiftIds};
    if (!nextShifts.add(shiftId)) {
      nextShifts.remove(shiftId);
    }
    return WorkSessionFilter.selection(
      sessionIds: nextSessions,
      shiftIds: nextShifts,
      includeWithoutSession: includeWithoutSession,
    );
  }

  /// Devuelve los IDs de sesión completos (sin turnos específicos marcados)
  /// y los IDs de turnos seleccionados para consultas SQL.
  ({Set<String> fullSessionIds, Set<String> selectedShiftIds}) resolveSqlScope(
    List<WorkShift> allShifts,
  ) {
    final sessionsWithSelectedShifts = <String>{};
    for (final shift in allShifts) {
      if (shiftIds.contains(shift.id)) {
        sessionsWithSelectedShifts.add(shift.sessionId);
      }
    }
    final fullSessions = sessionIds
        .where((id) => !sessionsWithSelectedShifts.contains(id))
        .toSet();
    return (fullSessionIds: fullSessions, selectedShiftIds: shiftIds);
  }

  @override
  List<Object?> get props => [sessionIds, shiftIds, includeWithoutSession];
}

/// Evalúa si un movimiento coincide con la selección jerárquica sesión → turnos.
/// Si una sesión está seleccionada sin turnos específicos, incluye toda la sesión;
/// si tiene uno o más turnos marcados, filtra solo esos turnos de esa sesión.
bool matchesSessionAndShiftFilter({
  required String? sessionId,
  required String? shiftId,
  required Set<String> selectedSessionIds,
  required Set<String> selectedShiftIds,
  required bool includeWithoutSession,
  required Map<String, String> shiftSessionById,
}) {
  if (selectedSessionIds.isEmpty &&
      selectedShiftIds.isEmpty &&
      !includeWithoutSession) {
    return true;
  }
  if (sessionId == null) return includeWithoutSession;
  if (!selectedSessionIds.contains(sessionId) &&
      !selectedShiftIds.any((id) => shiftSessionById[id] == sessionId)) {
    return false;
  }
  final hasShiftFilterForSession = selectedShiftIds.any(
    (id) => shiftSessionById[id] == sessionId,
  );
  if (!hasShiftFilterForSession) return true;
  return shiftId != null && selectedShiftIds.contains(shiftId);
}

/// Formatea una etiqueta limpia de [WorkSession] para filtros: fecha con mes en
/// texto, hora de inicio y hora de cierre (o `· Abierta`), omitiendo descripción.
String formatWorkSessionLabel(WorkSession session, {String? timezoneId}) {
  final start = Formatters.formatDateTime(
    session.openedAt,
    timezoneId: timezoneId,
  );
  final statusSuffix = session.isOpen
      ? ' · Abierta'
      : ' – ${Formatters.formatTime(session.closedAt!, timezoneId: timezoneId)}';
  return '$start$statusSuffix';
}

/// Formatea una etiqueta compacta de [WorkShift] mostrando quién atendió,
/// etiqueta opcional y rango horario del turno.
String formatWorkShiftLabel(
  WorkShift shift, {
  required int index,
  Map<String, String> personNamesById = const {},
  String? timezoneId,
}) {
  final personName = shift.personId == null
      ? null
      : personNamesById[shift.personId!];
  final customLabel = shift.label?.trim();
  final startTime = Formatters.formatTime(
    shift.openedAt,
    timezoneId: timezoneId,
  );
  final timeRange = shift.isOpen
      ? '$startTime · Activo'
      : '$startTime – ${Formatters.formatTime(shift.closedAt!, timezoneId: timezoneId)}';

  final titleParts = <String>[
    if (personName != null && personName.isNotEmpty) personName,
    if (customLabel != null && customLabel.isNotEmpty) customLabel,
  ];
  final title = titleParts.isEmpty
      ? 'Turno ${index + 1}'
      : titleParts.join(' · ');
  return '$title · $timeRange';
}

/// Construye las filas de sesiones con sus turnos indentados debajo cuando la
/// sesión está seleccionada, para reutilizar en acordeones y paneles de filtro.
List<Widget> buildSessionAndShiftFilterRows({
  required List<WorkSession> sessions,
  required List<WorkShift> shifts,
  required Set<String> selectedSessionIds,
  required Set<String> selectedShiftIds,
  required ValueChanged<String> onToggleSession,
  required void Function(String shiftId, String sessionId) onToggleShift,
  Map<String, int>? countBySessionId,
  Map<String, int>? countByShiftId,
  Map<String, String> personNamesById = const {},
  String? timezoneId,
}) {
  final shiftsBySession = <String, List<WorkShift>>{};
  for (final shift in shifts) {
    shiftsBySession.putIfAbsent(shift.sessionId, () => []).add(shift);
  }

  final widgets = <Widget>[];
  for (final session in sessions) {
    final isSessionChecked = selectedSessionIds.contains(session.id);
    final sessionShifts = shiftsBySession[session.id] ?? const <WorkShift>[];
    widgets.add(
      AppFilterCheckRow(
        icon: session.isOpen
            ? Icons.play_circle_outline_rounded
            : Icons.history_toggle_off_rounded,
        label: formatWorkSessionLabel(session, timezoneId: timezoneId),
        count: countBySessionId?[session.id] ?? 0,
        checked: isSessionChecked,
        onTap: () => onToggleSession(session.id),
      ),
    );
    if (isSessionChecked && sessionShifts.isNotEmpty) {
      for (var i = 0; i < sessionShifts.length; i++) {
        final shift = sessionShifts[i];
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(left: AppInsets.lg),
            child: AppFilterCheckRow(
              icon: shift.isOpen
                  ? Icons.person_pin_circle_outlined
                  : Icons.schedule_rounded,
              label: formatWorkShiftLabel(
                shift,
                index: i,
                personNamesById: personNamesById,
                timezoneId: timezoneId,
              ),
              count: countByShiftId?[shift.id] ?? 0,
              checked: selectedShiftIds.contains(shift.id),
              onTap: () => onToggleShift(shift.id, session.id),
            ),
          ),
        );
      }
    }
  }
  return widgets;
}

/// Sección reutilizable de filtro por sesión de trabajo y sus turnos para paneles `AppFilterPanelFrame`.
class WorkSessionFilterSection extends StatelessWidget {
  const WorkSessionFilterSection({
    super.key,
    required this.sessions,
    this.shifts = const [],
    this.personNamesById = const {},
    required this.selected,
    required this.onChanged,
    this.countBySessionId,
    this.countByShiftId,
    this.withoutSessionCount,
    this.allCount,
    this.showAllOption = false,
    this.isAllSelected = false,
    this.onResetToDefault,
    this.resetActionLabel,
    this.timezoneId,
  });

  final List<WorkSession> sessions;
  final List<WorkShift> shifts;
  final Map<String, String> personNamesById;
  final WorkSessionFilter? selected;
  final ValueChanged<WorkSessionFilter> onChanged;
  final Map<String, int>? countBySessionId;
  final Map<String, int>? countByShiftId;
  final int? withoutSessionCount;
  final int? allCount;
  final bool showAllOption;
  final bool isAllSelected;
  final VoidCallback? onResetToDefault;
  final String? resetActionLabel;
  final String? timezoneId;

  @override
  Widget build(BuildContext context) {
    if (sessions.isEmpty && (withoutSessionCount ?? 0) == 0) {
      return const SizedBox.shrink();
    }

    final current = selected;
    final hasAction = onResetToDefault != null
        ? current != null
        : (current?.isActive ?? false);

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppFilterSectionLabel(
          label: 'Sesión de trabajo',
          actionLabel: hasAction ? (resetActionLabel ?? 'Todas') : null,
          onAction:
              onResetToDefault ??
              () => onChanged(const WorkSessionFilter.all()),
        ),
        const SizedBox(height: AppInsets.xs),
        if (showAllOption)
          AppFilterCheckRow(
            icon: Icons.all_inclusive_rounded,
            label: 'Todas las sesiones',
            count: allCount ?? 0,
            checked: isAllSelected,
            onTap: () => isAllSelected && onResetToDefault != null
                ? onResetToDefault!()
                : onChanged(const WorkSessionFilter.all()),
          ),
        AppFilterCheckRow(
          icon: Icons.event_busy_outlined,
          label: 'Sin sesión',
          count: withoutSessionCount ?? 0,
          checked: current?.includeWithoutSession ?? false,
          onTap: () {
            final base = current ?? const WorkSessionFilter.all();
            final next = base.toggleWithoutSession();
            if (!next.isActive && onResetToDefault != null) {
              onResetToDefault!();
              return;
            }
            onChanged(next);
          },
        ),
        ...buildSessionAndShiftFilterRows(
          sessions: sessions,
          shifts: shifts,
          selectedSessionIds: current?.sessionIds ?? const {},
          selectedShiftIds: current?.shiftIds ?? const {},
          countBySessionId: countBySessionId,
          countByShiftId: countByShiftId,
          personNamesById: personNamesById,
          timezoneId: timezoneId,
          onToggleSession: (sessionId) {
            final base = current ?? const WorkSessionFilter.all();
            final sessionShiftIds = shifts
                .where((s) => s.sessionId == sessionId)
                .map((s) => s.id);
            final next = base.toggleSession(
              sessionId,
              sessionShiftIds: sessionShiftIds,
            );
            if (!next.isActive && onResetToDefault != null) {
              onResetToDefault!();
              return;
            }
            onChanged(next);
          },
          onToggleShift: (shiftId, sessionId) {
            final base = current ?? const WorkSessionFilter.all();
            onChanged(base.toggleShift(shiftId, sessionId: sessionId));
          },
        ),
      ],
    );
  }
}

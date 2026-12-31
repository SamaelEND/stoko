import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../domain/entities/work_session.dart';

/// Estado inmutable del filtro multi-selección por sesión de trabajo reutilizado
/// en Ventas, Bitácora y Consumo por Personal.
final class WorkSessionFilter extends Equatable {
  const WorkSessionFilter.all()
    : sessionIds = const {},
      includeWithoutSession = false;

  const WorkSessionFilter.withoutSession()
    : sessionIds = const {},
      includeWithoutSession = true;

  WorkSessionFilter.session(int id)
    : sessionIds = {id},
      includeWithoutSession = false;

  const WorkSessionFilter.selection({
    this.sessionIds = const {},
    this.includeWithoutSession = false,
  });

  final Set<int> sessionIds;
  final bool includeWithoutSession;

  bool get isActive => includeWithoutSession || sessionIds.isNotEmpty;

  bool get onlyWithoutSession => includeWithoutSession && sessionIds.isEmpty;

  int? get sessionId => !includeWithoutSession && sessionIds.length == 1
      ? sessionIds.first
      : null;

  bool matches(int? movementSessionId) {
    if (!isActive) return true;
    if (movementSessionId == null) return includeWithoutSession;
    return sessionIds.contains(movementSessionId);
  }

  WorkSessionFilter toggleWithoutSession() => WorkSessionFilter.selection(
    sessionIds: sessionIds,
    includeWithoutSession: !includeWithoutSession,
  );

  WorkSessionFilter toggleSession(int id) {
    final next = {...sessionIds};
    if (!next.add(id)) {
      next.remove(id);
    }
    return WorkSessionFilter.selection(
      sessionIds: next,
      includeWithoutSession: includeWithoutSession,
    );
  }

  @override
  List<Object?> get props => [sessionIds, includeWithoutSession];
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

/// Sección reutilizable de filtro por sesión de trabajo para paneles `AppFilterPanelFrame`.
class WorkSessionFilterSection extends StatelessWidget {
  const WorkSessionFilterSection({
    super.key,
    required this.sessions,
    required this.selected,
    required this.onChanged,
    this.countBySessionId,
    this.withoutSessionCount,
    this.allCount,
    this.showAllOption = false,
    this.isAllSelected = false,
    this.onResetToDefault,
    this.resetActionLabel,
    this.timezoneId,
  });

  final List<WorkSession> sessions;
  final WorkSessionFilter? selected;
  final ValueChanged<WorkSessionFilter> onChanged;
  final Map<int, int>? countBySessionId;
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
          label: 'SESIÓN DE TRABAJO',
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
        for (final session in sessions)
          AppFilterCheckRow(
            icon: session.isOpen
                ? Icons.play_circle_outline_rounded
                : Icons.history_toggle_off_rounded,
            label: formatWorkSessionLabel(session, timezoneId: timezoneId),
            count: countBySessionId?[session.id] ?? 0,
            checked: current?.sessionIds.contains(session.id) ?? false,
            onTap: () {
              final base = current ?? const WorkSessionFilter.all();
              final next = base.toggleSession(session.id);
              if (!next.isActive && onResetToDefault != null) {
                onResetToDefault!();
                return;
              }
              onChanged(next);
            },
          ),
      ],
    );
  }
}

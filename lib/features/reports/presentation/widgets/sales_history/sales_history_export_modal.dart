import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../service_points/domain/entities/work_session.dart';
import '../../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../../domain/entities/movement_log_entry.dart';

/// Selección confirmada del modal de exportación de `Reportes › Historial de ventas`.
final class SalesHistoryExportSelection {
  const SalesHistoryExportSelection({
    required this.entries,
    required this.sessionsSummary,
    required this.orderedSessionIds,
  });

  final List<MovementLogEntry> entries;
  final String sessionsSummary;
  final List<String> orderedSessionIds;
}

/// Modal adaptativo (BottomSheet en móvil, Dialog en escritorio) para elegir
/// qué sesiones y estado exportar en CSV o PDF desde `Historial de ventas`.
Future<SalesHistoryExportSelection?> showSalesHistoryExportModal({
  required BuildContext context,
  required String title,
  required String confirmLabel,
  required IconData confirmIcon,
  required String servicePointName,
  required List<MovementLogEntry> entries,
  required List<WorkSession> workSessions,
  String? timezoneId,
}) {
  return showAppBottomSheet<SalesHistoryExportSelection>(
    context: context,
    builder: (_) => _SalesHistoryExportModal(
      title: title,
      confirmLabel: confirmLabel,
      confirmIcon: confirmIcon,
      servicePointName: servicePointName,
      entries: entries,
      workSessions: workSessions,
      timezoneId: timezoneId,
    ),
  );
}

class _SalesHistoryExportModal extends StatefulWidget {
  const _SalesHistoryExportModal({
    required this.title,
    required this.confirmLabel,
    required this.confirmIcon,
    required this.servicePointName,
    required this.entries,
    required this.workSessions,
    this.timezoneId,
  });

  final String title;
  final String confirmLabel;
  final IconData confirmIcon;
  final String servicePointName;
  final List<MovementLogEntry> entries;
  final List<WorkSession> workSessions;
  final String? timezoneId;

  @override
  State<_SalesHistoryExportModal> createState() =>
      _SalesHistoryExportModalState();
}

class _SalesHistoryExportModalState extends State<_SalesHistoryExportModal> {
  late final Set<String> _selectedSessionIds = {
    for (final s in widget.workSessions) s.id,
  };
  bool _includeWithoutSession = true;

  bool get _hasWithoutSession =>
      widget.entries.any((e) => e.movement.sessionId == null);

  List<MovementLogEntry> get _matchingEntries {
    return widget.entries
        .where((entry) {
          if (widget.workSessions.isNotEmpty || _hasWithoutSession) {
            final sid = entry.movement.sessionId;
            if (sid == null) {
              if (!_includeWithoutSession) return false;
            } else if (!_selectedSessionIds.contains(sid)) {
              return false;
            }
          }
          return true;
        })
        .toList(growable: false);
  }

  String _buildSessionsSummary() {
    final allSessionsSelected =
        (!_hasWithoutSession || _includeWithoutSession) &&
        _selectedSessionIds.length == widget.workSessions.length;
    if (allSessionsSelected) {
      if (widget.workSessions.isEmpty) return 'Sin sesión';
      return 'Todas (${widget.workSessions.length})';
    }

    final labels = <String>[
      for (final s in widget.workSessions)
        if (_selectedSessionIds.contains(s.id))
          formatWorkSessionLabel(s, timezoneId: widget.timezoneId),
      if (_hasWithoutSession && _includeWithoutSession) 'Sin sesión',
    ];
    if (labels.isEmpty) return 'Ninguna';
    if (labels.length <= 2) return labels.join(' · ');
    return '${labels.take(2).join(' · ')} (+${labels.length - 2} más)';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final matching = _matchingEntries;

    final countBySessionId = <String, int>{};
    var withoutSessionCount = 0;
    for (final entry in widget.entries) {
      final sid = entry.movement.sessionId;
      if (sid == null) {
        withoutSessionCount++;
      } else {
        countBySessionId[sid] = (countBySessionId[sid] ?? 0) + 1;
      }
    }

    final allSessionsSelected =
        (!_hasWithoutSession || _includeWithoutSession) &&
        _selectedSessionIds.length == widget.workSessions.length;
    final showSessions = widget.workSessions.isNotEmpty || _hasWithoutSession;

    return AppModalLayout(
      title: widget.title,
      subtitle:
          '${widget.servicePointName} · ${matching.length} de ${widget.entries.length} registros',
      confirmText: widget.confirmLabel,
      confirmIcon: widget.confirmIcon,
      onConfirm: matching.isEmpty
          ? null
          : () => Navigator.of(context).pop(
              SalesHistoryExportSelection(
                entries: matching,
                sessionsSummary: _buildSessionsSummary(),
                orderedSessionIds: widget.workSessions
                    .map((s) => s.id)
                    .toList(growable: false),
              ),
            ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (showSessions) ...[
            AppFilterSectionLabel(
              label: 'Sesiones a exportar',
              actionLabel: allSessionsSelected ? 'Ninguna' : 'Todas',
              onAction: () => setState(() {
                if (allSessionsSelected) {
                  _selectedSessionIds.clear();
                  _includeWithoutSession = false;
                } else {
                  _selectedSessionIds
                    ..clear()
                    ..addAll(widget.workSessions.map((s) => s.id));
                  _includeWithoutSession = true;
                }
              }),
            ),
            const SizedBox(height: AppInsets.xs),
            if (_hasWithoutSession)
              AppFilterCheckRow(
                icon: Icons.event_busy_outlined,
                label: 'Sin sesión',
                count: withoutSessionCount,
                checked: _includeWithoutSession,
                onTap: () => setState(
                  () => _includeWithoutSession = !_includeWithoutSession,
                ),
              ),
            for (final session in widget.workSessions)
              AppFilterCheckRow(
                icon: session.isOpen
                    ? Icons.play_circle_outline_rounded
                    : Icons.history_toggle_off_rounded,
                label: formatWorkSessionLabel(
                  session,
                  timezoneId: widget.timezoneId,
                ),
                count: countBySessionId[session.id] ?? 0,
                checked: _selectedSessionIds.contains(session.id),
                onTap: () => setState(() {
                  if (!_selectedSessionIds.remove(session.id)) {
                    _selectedSessionIds.add(session.id);
                  }
                }),
              ),
          ],
          if (matching.isEmpty) ...[
            const SizedBox(height: AppInsets.md),
            Text(
              'Selecciona al menos una sesión con registros para exportar.',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
          ],
        ],
      ),
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/popovers/app_filter_panel_components.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../inventory/domain/entities/category.dart';
import '../../../../inventory/domain/entities/movement_type.dart';
import '../../../../service_points/domain/entities/work_session.dart';
import '../../../../service_points/presentation/widgets/work_session_filter_section.dart';
import '../../../domain/entities/movement_log_entry.dart';
import '../../../domain/utils/report_exporter.dart';

enum _ExportAccordion { sessions, types, categories }

/// Selección confirmada del modal de exportación de Bitácora con resumen de alcance.
final class MovementLogExportSelection {
  const MovementLogExportSelection({
    required this.entries,
    required this.scopeSummary,
    required this.orderedSessionIds,
  });

  final List<MovementLogEntry> entries;
  final String scopeSummary;
  final List<String> orderedSessionIds;
}

/// Modal adaptativo (BottomSheet en móvil, Dialog en escritorio) para elegir
/// qué subconjunto de movimientos de Bitácora exportar (CSV o PDF).
///
/// Por defecto viene **todo seleccionado** y el primer acordeón abierto;
/// al abrir otro acordeón el anterior se oculta automáticamente.
Future<MovementLogExportSelection?> showMovementLogExportModal({
  required BuildContext context,
  required String title,
  required String confirmLabel,
  required IconData confirmIcon,
  required String servicePointName,
  required List<MovementLogEntry> entries,
  required List<Category> categories,
  required List<WorkSession> workSessions,
  String? timezoneId,
}) {
  return showAppBottomSheet<MovementLogExportSelection>(
    context: context,
    builder: (modalContext) => _MovementLogExportModal(
      title: title,
      confirmLabel: confirmLabel,
      confirmIcon: confirmIcon,
      servicePointName: servicePointName,
      entries: entries,
      categories: categories,
      workSessions: workSessions,
      timezoneId: timezoneId,
    ),
  );
}

class _MovementLogExportModal extends StatefulWidget {
  const _MovementLogExportModal({
    required this.title,
    required this.confirmLabel,
    required this.confirmIcon,
    required this.servicePointName,
    required this.entries,
    required this.categories,
    required this.workSessions,
    this.timezoneId,
  });

  final String title;
  final String confirmLabel;
  final IconData confirmIcon;
  final String servicePointName;
  final List<MovementLogEntry> entries;
  final List<Category> categories;
  final List<WorkSession> workSessions;
  final String? timezoneId;

  @override
  State<_MovementLogExportModal> createState() =>
      _MovementLogExportModalState();
}

class _MovementLogExportModalState extends State<_MovementLogExportModal> {
  late final Set<String> _selectedSessionIds = {
    for (final s in widget.workSessions) s.id,
  };
  bool _includeWithoutSession = true;
  late final Set<MovementType> _selectedTypes = Set<MovementType>.from(
    MovementType.values,
  );
  late final Set<String> _selectedCategoryIds = {
    for (final c in widget.categories) c.id,
  };
  late _ExportAccordion? _expanded = widget.workSessions.isNotEmpty
      ? _ExportAccordion.sessions
      : _ExportAccordion.types;

  List<MovementLogEntry> get _matchingEntries {
    return widget.entries
        .where((entry) {
          if (!_selectedTypes.contains(entry.movement.type)) return false;
          if (widget.categories.isNotEmpty &&
              !_selectedCategoryIds.contains(entry.product.categoryId)) {
            return false;
          }
          if (widget.workSessions.isNotEmpty) {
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

  void _toggleAccordion(_ExportAccordion key) {
    setState(() => _expanded = _expanded == key ? null : key);
  }

  String _buildScopeSummary({
    required bool allSessionsSelected,
    required bool allTypesSelected,
    required bool allCategoriesSelected,
  }) {
    final parts = <String>[];
    if (widget.workSessions.isNotEmpty) {
      if (allSessionsSelected) {
        parts.add('Sesiones: Todas (${widget.workSessions.length})');
      } else {
        final labels = [
          for (final s in widget.workSessions)
            if (_selectedSessionIds.contains(s.id))
              formatWorkSessionLabel(s, timezoneId: widget.timezoneId),
          if (_includeWithoutSession) 'Sin sesión',
        ];
        final text = labels.length <= 2
            ? labels.join(', ')
            : '${labels.take(2).join(', ')} (+${labels.length - 2} más)';
        parts.add('Sesiones: $text');
      }
    }
    if (!allTypesSelected) {
      final typeLabels = _selectedTypes
          .map(ReportExporter.movementTypeLabel)
          .join(', ');
      parts.add('Tipos: $typeLabels');
    }
    if (widget.categories.isNotEmpty && !allCategoriesSelected) {
      final catLabels = widget.categories
          .where((c) => _selectedCategoryIds.contains(c.id))
          .map((c) => c.name)
          .join(', ');
      parts.add('Categorías: $catLabels');
    }
    return parts.join(' · ');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final matching = _matchingEntries;

    final countBySessionId = <String, int>{};
    var withoutSessionCount = 0;
    for (final e in widget.entries) {
      final sid = e.movement.sessionId;
      if (sid == null) {
        withoutSessionCount++;
      } else {
        countBySessionId[sid] = (countBySessionId[sid] ?? 0) + 1;
      }
    }

    final allSessionsSelected =
        _includeWithoutSession &&
        _selectedSessionIds.length == widget.workSessions.length;
    final allTypesSelected =
        _selectedTypes.length == MovementType.values.length;
    final allCategoriesSelected =
        _selectedCategoryIds.length == widget.categories.length;

    return AppModalLayout(
      title: widget.title,
      subtitle:
          '${widget.servicePointName} · ${matching.length} de ${widget.entries.length} movimientos',
      confirmText: widget.confirmLabel,
      confirmIcon: widget.confirmIcon,
      onConfirm: matching.isEmpty
          ? null
          : () => Navigator.of(context).pop(
              MovementLogExportSelection(
                entries: matching,
                scopeSummary: _buildScopeSummary(
                  allSessionsSelected: allSessionsSelected,
                  allTypesSelected: allTypesSelected,
                  allCategoriesSelected: allCategoriesSelected,
                ),
                orderedSessionIds: widget.workSessions
                    .map((s) => s.id)
                    .toList(growable: false),
              ),
            ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (widget.workSessions.isNotEmpty) ...[
            AppFilterAccordionSection(
              title: 'SESIÓN DE TRABAJO',
              isExpanded: _expanded == _ExportAccordion.sessions,
              selectedSummary: allSessionsSelected
                  ? 'Todo'
                  : '${_selectedSessionIds.length + (_includeWithoutSession ? 1 : 0)}',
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
              onToggle: () => _toggleAccordion(_ExportAccordion.sessions),
              children: [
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
            ),
          ],
          const SizedBox(height: AppInsets.sm),
          AppFilterAccordionSection(
            title: 'TIPO DE MOVIMIENTO',
            isExpanded: _expanded == _ExportAccordion.types,
            selectedSummary: allTypesSelected
                ? 'Todo'
                : '${_selectedTypes.length}',
            actionLabel: allTypesSelected ? 'Ninguno' : 'Todos',
            onAction: () => setState(() {
              if (allTypesSelected) {
                _selectedTypes.clear();
              } else {
                _selectedTypes
                  ..clear()
                  ..addAll(MovementType.values);
              }
            }),
            onToggle: () => _toggleAccordion(_ExportAccordion.types),
            children: [
              for (final type in MovementType.values)
                AppFilterCheckRow(
                  label: ReportExporter.movementTypeLabel(type),
                  count: widget.entries
                      .where((e) => e.movement.type == type)
                      .length,
                  checked: _selectedTypes.contains(type),
                  onTap: () => setState(() {
                    if (!_selectedTypes.remove(type)) {
                      _selectedTypes.add(type);
                    }
                  }),
                ),
            ],
          ),
          if (widget.categories.isNotEmpty) ...[
            const SizedBox(height: AppInsets.sm),
            AppFilterAccordionSection(
              title: 'CATEGORÍA',
              isExpanded: _expanded == _ExportAccordion.categories,
              selectedSummary: allCategoriesSelected
                  ? 'Todo'
                  : '${_selectedCategoryIds.length}',
              actionLabel: allCategoriesSelected ? 'Ninguna' : 'Todas',
              onAction: () => setState(() {
                if (allCategoriesSelected) {
                  _selectedCategoryIds.clear();
                } else {
                  _selectedCategoryIds
                    ..clear()
                    ..addAll(widget.categories.map((c) => c.id));
                }
              }),
              onToggle: () => _toggleAccordion(_ExportAccordion.categories),
              children: [
                for (final cat in widget.categories)
                  AppFilterCheckRow(
                    label: cat.name,
                    count: widget.entries
                        .where((e) => e.product.categoryId == cat.id)
                        .length,
                    checked: _selectedCategoryIds.contains(cat.id),
                    onTap: () => setState(() {
                      if (!_selectedCategoryIds.remove(cat.id)) {
                        _selectedCategoryIds.add(cat.id);
                      }
                    }),
                  ),
              ],
            ),
          ],
          if (matching.isEmpty) ...[
            const SizedBox(height: AppInsets.md),
            Text(
              'Selecciona al menos un movimiento para exportar.',
              style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
            ),
          ],
        ],
      ),
    );
  }
}

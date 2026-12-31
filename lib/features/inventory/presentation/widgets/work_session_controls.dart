import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../core/theme/app_custom_colors.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../service_points/domain/entities/work_session.dart';

/// Formatea un texto compacto para indicar la sesión activa en el encabezado.
String formatActiveSessionHeaderText(
  WorkSession session, {
  String? timezoneId,
}) {
  final startText = Formatters.formatDateTime(
    session.openedAt,
    timezoneId: timezoneId,
  );
  final desc = session.description?.trim();
  if (desc != null && desc.isNotEmpty) {
    return '$desc · $startText';
  }
  return 'Sesión activa · $startText';
}

/// Chip compacto de solo lectura que muestra en el `AppPageHeader` que hay una
/// sesión de trabajo activa junto con su fecha y hora de inicio.
class WorkSessionStatusChip extends StatelessWidget {
  const WorkSessionStatusChip({
    super.key,
    required this.session,
    this.timezoneId,
  });

  final WorkSession session;
  final String? timezoneId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = context.customColors.feedbackSuccess;
    final label = formatActiveSessionHeaderText(
      session,
      timezoneId: timezoneId,
    );

    return Material(
      color: accent.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.pill),
        side: BorderSide(color: accent.withValues(alpha: 0.38)),
      ),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppInsets.sm + 2,
            vertical: AppInsets.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.play_circle_filled_rounded, size: 15, color: accent),
              const SizedBox(width: AppInsets.xs),
              Flexible(
                child: Text(
                  label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Abre el modal adaptativo (BottomSheet en móvil, Dialog en escritorio) para
/// iniciar una sesión mostrando fecha/hora de inicio y descripción opcional.
Future<bool?> showOpenWorkSessionModal({
  required BuildContext context,
  required String servicePointName,
  String? timezoneId,
  required Future<String?> Function({
    String? description,
    required DateTime openedAt,
  })
  onSubmit,
}) {
  final openedAt = DateTime.now().toUtc();
  return showAppBottomSheet<bool>(
    context: context,
    builder: (modalContext) => _OpenWorkSessionModal(
      servicePointName: servicePointName,
      timezoneId: timezoneId,
      openedAt: openedAt,
      onSubmit: onSubmit,
    ),
  );
}

/// Muestra el diálogo estándar de confirmación antes de cerrar una sesión abierta.
Future<bool> showCloseWorkSessionConfirmDialog({
  required BuildContext context,
  required WorkSession session,
  String? timezoneId,
}) {
  final startLabel = Formatters.formatDateTime(
    session.openedAt,
    timezoneId: timezoneId,
  );
  final desc = session.description?.trim();
  final label = (desc != null && desc.isNotEmpty)
      ? '«$desc» (iniciada $startLabel)'
      : 'iniciada $startLabel';
  return showAppConfirmDialog(
    context: context,
    title: 'Cerrar sesión de trabajo',
    message:
        '¿Deseas cerrar la sesión $label? Los movimientos futuros se registrarán sin sesión hasta que inicies una nueva.',
    confirmLabel: 'Cerrar sesión',
    isDestructive: true,
  );
}

/// Ejecuta el flujo completo de apertura de sesión (modal + feedback en SnackBar).
Future<void> runOpenWorkSessionFlow({
  required BuildContext context,
  required String servicePointName,
  String? timezoneId,
  required Future<String?> Function({
    String? description,
    required DateTime openedAt,
  })
  onSubmit,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final opened = await showOpenWorkSessionModal(
    context: context,
    servicePointName: servicePointName,
    timezoneId: timezoneId,
    onSubmit: onSubmit,
  );
  if (opened == true && context.mounted) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Sesión de trabajo iniciada.')),
    );
  }
}

/// Ejecuta el flujo completo de cierre de sesión (confirmación + feedback en SnackBar).
Future<void> runCloseWorkSessionFlow({
  required BuildContext context,
  required WorkSession session,
  String? timezoneId,
  required Future<String?> Function() onConfirmClose,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await showCloseWorkSessionConfirmDialog(
    context: context,
    session: session,
    timezoneId: timezoneId,
  );
  if (!confirmed || !context.mounted) return;
  final error = await onConfirmClose();
  if (context.mounted) {
    messenger.showSnackBar(
      SnackBar(content: Text(error ?? 'Sesión de trabajo cerrada.')),
    );
  }
}

class _OpenWorkSessionModal extends StatefulWidget {
  const _OpenWorkSessionModal({
    required this.servicePointName,
    this.timezoneId,
    required this.openedAt,
    required this.onSubmit,
  });

  final String servicePointName;
  final String? timezoneId;
  final DateTime openedAt;
  final Future<String?> Function({
    String? description,
    required DateTime openedAt,
  })
  onSubmit;

  @override
  State<_OpenWorkSessionModal> createState() => _OpenWorkSessionModalState();
}

class _OpenWorkSessionModalState extends State<_OpenWorkSessionModal> {
  final _descriptionController = TextEditingController();
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await widget.onSubmit(
      description: _descriptionController.text.trim(),
      openedAt: widget.openedAt,
    );
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _isSubmitting = false;
        _errorMessage = error;
      });
      return;
    }
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final dateText = Formatters.formatDate(
      widget.openedAt,
      timezoneId: widget.timezoneId,
    );
    final timeText = Formatters.formatTime(
      widget.openedAt,
      timezoneId: widget.timezoneId,
    );

    return AppModalLayout(
      title: 'Iniciar sesión',
      subtitle: widget.servicePointName,
      errorMessage: _errorMessage,
      confirmText: 'Iniciar sesión',
      confirmIcon: Icons.play_arrow_rounded,
      isSubmitting: _isSubmitting,
      onConfirm: _submit,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(AppInsets.md),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadii.field),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Wrap(
              spacing: AppInsets.lg,
              runSpacing: AppInsets.sm,
              children: [
                _DateTimeChip(
                  icon: Icons.calendar_today_outlined,
                  label: 'Fecha de inicio',
                  value: dateText,
                ),
                _DateTimeChip(
                  icon: Icons.schedule_outlined,
                  label: 'Hora de inicio',
                  value: timeText,
                ),
              ],
            ),
          ),
          const SizedBox(height: AppInsets.lg),
          TextField(
            controller: _descriptionController,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            maxLength: 80,
            onSubmitted: (_) => _submit(),
            decoration: const InputDecoration(
              labelText: 'Descripción (opcional)',
              hintText: 'Ej. Turno tarde, Turno noche...',
            ),
          ),
        ],
      ),
    );
  }
}

class _DateTimeChip extends StatelessWidget {
  const _DateTimeChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: colors.primary),
        const SizedBox(width: AppInsets.sm),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_confirm_dialog.dart';
import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/presentation/widgets/smart_dropdown_field.dart';
import '../../../../../core/theme/app_custom_colors.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/extensions/notification_utils.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../../service_points/domain/entities/work_session.dart';
import '../../../../service_points/domain/entities/work_shift.dart';

/// Formatea un texto compacto para indicar la sesión y el turno/responsable
/// activos en el encabezado (móvil y escritorio).
String formatActiveSessionHeaderText(
  WorkSession session, {
  WorkShift? activeShift,
  String? activeOperatorName,
  bool isFirstShift = true,
  String? timezoneId,
}) {
  final effectiveTime = activeShift?.openedAt ?? session.openedAt;
  final startText = Formatters.formatDateTime(
    effectiveTime,
    timezoneId: timezoneId,
  );
  final shiftLabel = activeShift?.label?.trim();
  final sessionDesc = session.description?.trim();
  final operatorName = activeOperatorName?.trim();

  // Si el turno activo tiene etiqueta propia, reemplaza la descripción inicial.
  // Si es un relevo sin etiqueta, evita arrastrar la descripción del turno previo.
  final title = (shiftLabel != null && shiftLabel.isNotEmpty)
      ? shiftLabel
      : (isFirstShift && sessionDesc != null && sessionDesc.isNotEmpty)
      ? sessionDesc
      : null;

  final parts = <String>[
    ?title,
    if (operatorName != null && operatorName.isNotEmpty) operatorName,
    if (title == null && (operatorName == null || operatorName.isEmpty))
      'Sesión activa',
    startText,
  ];
  return parts.join(' · ');
}

/// Chip compacto de solo lectura que muestra en el `AppPageHeader` que hay una
/// sesión de trabajo activa junto con su turno y responsable actuales.
class WorkSessionStatusChip extends StatelessWidget {
  const WorkSessionStatusChip({
    super.key,
    required this.session,
    this.activeShift,
    this.activeOperatorName,
    this.isFirstShift = true,
    this.timezoneId,
  });

  final WorkSession session;
  final WorkShift? activeShift;
  final String? activeOperatorName;
  final bool isFirstShift;
  final String? timezoneId;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = context.customColors.feedbackSuccess;
    final label = formatActiveSessionHeaderText(
      session,
      activeShift: activeShift,
      activeOperatorName: activeOperatorName,
      isFirstShift: isFirstShift,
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
        constraints: const BoxConstraints(maxWidth: 340),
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
  List<Person> people = const [],
  VoidCallback? onGoToPeople,
  String? timezoneId,
  required Future<String?> Function({
    String? description,
    String? operatorPersonId,
    required DateTime openedAt,
  })
  onSubmit,
}) {
  final openedAt = DateTime.now().toUtc();
  return showAppBottomSheet<bool>(
    context: context,
    builder: (modalContext) => _OpenWorkSessionModal(
      servicePointName: servicePointName,
      people: people,
      onGoToPeople: onGoToPeople,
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
  List<Person> people = const [],
  VoidCallback? onGoToPeople,
  String? timezoneId,
  required Future<String?> Function({
    String? description,
    String? operatorPersonId,
    required DateTime openedAt,
  })
  onSubmit,
}) async {
  final opened = await showOpenWorkSessionModal(
    context: context,
    servicePointName: servicePointName,
    people: people,
    onGoToPeople: onGoToPeople,
    timezoneId: timezoneId,
    onSubmit: onSubmit,
  );
  if (opened == true && context.mounted) {
    context.showNotificationSuccess(message: 'Sesión de trabajo iniciada.');
  }
}

/// Ejecuta el flujo completo de cierre de sesión (confirmación + feedback).
Future<void> runCloseWorkSessionFlow({
  required BuildContext context,
  required WorkSession session,
  String? timezoneId,
  required Future<String?> Function() onConfirmClose,
}) async {
  final confirmed = await showCloseWorkSessionConfirmDialog(
    context: context,
    session: session,
    timezoneId: timezoneId,
  );
  if (!confirmed || !context.mounted) return;
  final error = await onConfirmClose();
  if (!context.mounted) return;
  if (error != null) {
    context.showNotificationError(message: error);
  } else {
    context.showNotificationSuccess(message: 'Sesión de trabajo cerrada.');
  }
}

class _OpenWorkSessionModal extends StatefulWidget {
  const _OpenWorkSessionModal({
    required this.servicePointName,
    required this.people,
    this.onGoToPeople,
    this.timezoneId,
    required this.openedAt,
    required this.onSubmit,
  });

  final String servicePointName;
  final List<Person> people;
  final VoidCallback? onGoToPeople;
  final String? timezoneId;
  final DateTime openedAt;
  final Future<String?> Function({
    String? description,
    String? operatorPersonId,
    required DateTime openedAt,
  })
  onSubmit;

  @override
  State<_OpenWorkSessionModal> createState() => _OpenWorkSessionModalState();
}

class _OpenWorkSessionModalState extends State<_OpenWorkSessionModal> {
  final _descriptionController = TextEditingController();
  late String? _operatorPersonId = widget.people.length == 1
      ? widget.people.first.id
      : null;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSubmitting) return;
    if (widget.people.isEmpty) {
      setState(
        () => _errorMessage =
            'Registra al menos una persona habilitada para atender turnos.',
      );
      return;
    }
    if (_operatorPersonId == null) {
      setState(
        () => _errorMessage = 'Selecciona quién atiende el primer turno.',
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await widget.onSubmit(
      description: _descriptionController.text.trim(),
      operatorPersonId: _operatorPersonId,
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
      onConfirm: widget.people.isEmpty ? null : _submit,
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
          if (widget.people.isEmpty) ...[
            Container(
              padding: const EdgeInsets.all(AppInsets.md),
              decoration: BoxDecoration(
                color: colors.surfaceContainerHighest.withValues(alpha: 0.55),
                borderRadius: BorderRadius.circular(AppRadii.field),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aún no hay personal habilitado para atender turnos.',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: AppInsets.xs),
                  Text(
                    'Crea al menos una persona con «Atiende turnos» activo antes de iniciar sesión.',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: colors.onSurfaceVariant),
                  ),
                  if (widget.onGoToPeople != null) ...[
                    const SizedBox(height: AppInsets.md),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.of(context).pop(false);
                        widget.onGoToPeople!();
                      },
                      icon: const Icon(Icons.person_add_alt_1_outlined),
                      label: const Text('Ir a Personal'),
                    ),
                  ],
                ],
              ),
            ),
          ] else ...[
            SmartDropdownField<String?>(
              label: '¿Quién atiende este turno?',
              hintText: 'Selecciona una persona',
              initialValue: _operatorPersonId,
              enabled: !_isSubmitting,
              entries: [
                for (final person in widget.people)
                  DropdownMenuEntry<String?>(
                    value: person.id,
                    label: person.displayName,
                  ),
              ],
              onSelected: (value) => setState(() {
                _operatorPersonId = value;
                _errorMessage = null;
              }),
            ),
            const SizedBox(height: AppInsets.md),
            TextField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 80,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Descripción de la jornada (opcional)',
                hintText: 'Ej. Jornada sábado, Evento centro...',
              ),
            ),
          ],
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

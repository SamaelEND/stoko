import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/presentation/widgets/smart_dropdown_field.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../../../core/utils/extensions/notification_utils.dart';
import '../../../../../core/utils/formatters.dart';
import '../../../../people/domain/entities/person.dart';
import '../../../../service_points/domain/entities/work_shift.dart';

/// Ejecuta el flujo completo de cambio de turno dentro de la sesión abierta.
Future<void> runSwitchWorkShiftFlow({
  required BuildContext context,
  required String servicePointName,
  required List<Person> people,
  VoidCallback? onGoToPeople,
  WorkShift? currentShift,
  String? currentOperatorName,
  String? timezoneId,
  required Future<String?> Function({
    String? personId,
    String? label,
    required DateTime switchedAt,
  })
  onSubmit,
}) async {
  final switchedAt = DateTime.now().toUtc();
  final switched = await showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _SwitchWorkShiftModal(
      servicePointName: servicePointName,
      people: people,
      onGoToPeople: onGoToPeople,
      currentShift: currentShift,
      currentOperatorName: currentOperatorName,
      timezoneId: timezoneId,
      switchedAt: switchedAt,
      onSubmit: onSubmit,
    ),
  );
  if (switched == true && context.mounted) {
    context.showNotificationSuccess(message: 'Cambio de turno registrado.');
  }
}

class _SwitchWorkShiftModal extends StatefulWidget {
  const _SwitchWorkShiftModal({
    required this.servicePointName,
    required this.people,
    this.onGoToPeople,
    this.currentShift,
    this.currentOperatorName,
    this.timezoneId,
    required this.switchedAt,
    required this.onSubmit,
  });

  final String servicePointName;
  final List<Person> people;
  final VoidCallback? onGoToPeople;
  final WorkShift? currentShift;
  final String? currentOperatorName;
  final String? timezoneId;
  final DateTime switchedAt;
  final Future<String?> Function({
    String? personId,
    String? label,
    required DateTime switchedAt,
  })
  onSubmit;

  @override
  State<_SwitchWorkShiftModal> createState() => _SwitchWorkShiftModalState();
}

class _SwitchWorkShiftModalState extends State<_SwitchWorkShiftModal> {
  final _labelController = TextEditingController();
  String? _selectedPersonId;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    // Si solo hay 1 persona habilitada o 1 relevo distinto al actual, preselecciona.
    if (widget.people.length == 1) {
      _selectedPersonId = widget.people.first.id;
    } else if (widget.currentShift?.personId != null) {
      final others = widget.people
          .where((p) => p.id != widget.currentShift!.personId)
          .toList(growable: false);
      if (others.length == 1) {
        _selectedPersonId = others.first.id;
      }
    }
  }

  @override
  void dispose() {
    _labelController.dispose();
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
    if (_selectedPersonId == null) {
      setState(
        () => _errorMessage = 'Selecciona quién atiende el nuevo turno.',
      );
      return;
    }
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await widget.onSubmit(
      personId: _selectedPersonId,
      label: _labelController.text.trim(),
      switchedAt: widget.switchedAt,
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
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final timeText = Formatters.formatTime(
      widget.switchedAt,
      timezoneId: widget.timezoneId,
    );

    final entries = <DropdownMenuEntry<String?>>[
      for (final person in widget.people)
        DropdownMenuEntry<String?>(value: person.id, label: person.displayName),
    ];

    return AppModalLayout(
      title: 'Cambiar turno',
      subtitle: '${widget.servicePointName} · Relevo $timeText',
      errorMessage: _errorMessage,
      confirmText: 'Iniciar nuevo turno',
      confirmIcon: Icons.swap_horiz_rounded,
      isSubmitting: _isSubmitting,
      onConfirm: widget.people.isEmpty ? null : _submit,
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.currentOperatorName != null ||
              widget.currentShift?.label != null) ...[
            Container(
              padding: const EdgeInsets.all(AppInsets.md),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(AppRadii.field),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Text(
                'Turno actual: ${[?widget.currentOperatorName, if (widget.currentShift?.label?.isNotEmpty == true) widget.currentShift!.label!].join(' · ')}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: AppInsets.md),
          ],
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
                    'No hay personal habilitado para atender turnos.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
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
              initialValue: _selectedPersonId,
              entries: entries,
              enabled: !_isSubmitting,
              onSelected: (value) => setState(() {
                _selectedPersonId = value;
                _errorMessage = null;
              }),
            ),
            const SizedBox(height: AppInsets.md),
            TextField(
              controller: _labelController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 40,
              onSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Nombre del turno (opcional)',
                hintText: 'Ej. Turno tarde, Turno noche...',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

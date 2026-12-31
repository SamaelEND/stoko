import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/person.dart';

/// Formulario adaptativo para alta rápida o edición de personal (nombre completo y alias opcional).
Future<bool?> showPersonFormDialog({
  required BuildContext context,
  Person? initialPerson,
  required Future<String?> Function(
    String name,
    String? alias,
    bool canAttend,
    bool isActive,
  )
  onSave,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) =>
        _PersonFormDialog(initialPerson: initialPerson, onSave: onSave),
  );
}

class _PersonFormDialog extends StatefulWidget {
  const _PersonFormDialog({this.initialPerson, required this.onSave});

  final Person? initialPerson;
  final Future<String?> Function(
    String name,
    String? alias,
    bool canAttend,
    bool isActive,
  )
  onSave;

  @override
  State<_PersonFormDialog> createState() => _PersonFormDialogState();
}

class _PersonFormDialogState extends State<_PersonFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _aliasController;
  late bool _canAttend;
  late bool _isActive;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isEditing => widget.initialPerson != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialPerson?.name ?? '',
    );
    _aliasController = TextEditingController(
      text: widget.initialPerson?.alias ?? '',
    );
    _canAttend = widget.initialPerson?.canAttend ?? true;
    _isActive = widget.initialPerson?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _aliasController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await widget.onSave(
      _nameController.text,
      _aliasController.text,
      _canAttend,
      _isActive,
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
    return AppModalLayout(
      title: _isEditing ? 'Editar persona' : 'Nueva persona',
      confirmText: _isEditing ? 'Guardar cambios' : 'Agregar persona',
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onConfirm: _submit,
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nombre completo',
                hintText: 'Ej. Pedro Hernández',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa el nombre completo de la persona.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppInsets.lg),
            TextFormField(
              controller: _aliasController,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
              decoration: const InputDecoration(
                labelText: 'Alias (opcional)',
                hintText: 'Ej. Pete, Mari',
                helperText:
                    'Opcional para identificar rápido en ventas o consumos.',
              ),
            ),
            const SizedBox(height: AppInsets.md),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Atiende turnos'),
              subtitle: const Text(
                'Disponible para iniciar y relevar turnos (no afecta a quién se le vende; por defecto es Cliente general).',
              ),
              value: _canAttend,
              onChanged: _isSubmitting
                  ? null
                  : (value) => setState(() => _canAttend = value),
            ),
            if (_isEditing) ...[
              const SizedBox(height: AppInsets.lg),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Persona activa'),
                subtitle: const Text(
                  'Las personas inactivas no aparecen en el registro rápido.',
                ),
                value: _isActive,
                onChanged: _isSubmitting
                    ? null
                    : (value) => setState(() => _isActive = value),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

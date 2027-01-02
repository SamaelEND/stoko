import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/package.dart';

/// Formulario adaptativo (bottom sheet en móvil, diálogo en escritorio)
/// para crear o editar una presentación del catálogo global.
Future<bool?> showPackageFormDialog({
  required BuildContext context,
  Package? initialPackage,
  required Future<String?> Function(
    String name,
    String description,
    bool isActive,
  )
  onSave,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) =>
        _PackageFormDialog(initialPackage: initialPackage, onSave: onSave),
  );
}

class _PackageFormDialog extends StatefulWidget {
  const _PackageFormDialog({this.initialPackage, required this.onSave});

  final Package? initialPackage;
  final Future<String?> Function(String name, String description, bool isActive)
  onSave;

  @override
  State<_PackageFormDialog> createState() => _PackageFormDialogState();
}

class _PackageFormDialogState extends State<_PackageFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late bool _isActive;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isEditing => widget.initialPackage != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialPackage?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.initialPackage?.description ?? '',
    );
    _isActive = widget.initialPackage?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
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
      _descriptionController.text,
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
      title: _isEditing ? 'Editar presentación' : 'Nueva presentación',
      confirmText: _isEditing ? 'Guardar cambios' : 'Crear presentación',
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
              enabled: !_isSubmitting,
              decoration: const InputDecoration(
                labelText: 'Nombre de la presentación',
                hintText: 'Ej. Caja, Paquete, Docena',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Ingresa un nombre para la presentación.'
                  : null,
            ),
            const SizedBox(height: AppInsets.lg),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              maxLength: 120,
              maxLines: 2,
              minLines: 1,
              enabled: !_isSubmitting,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Ej. Contenedor con varias unidades',
                helperText:
                    'Ayuda a identificar cuándo usar esta presentación.',
                helperMaxLines: 2,
              ),
            ),
            if (_isEditing) ...[
              const SizedBox(height: AppInsets.lg),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Presentación activa'),
                subtitle: const Text(
                  'Las presentaciones inactivas no se ofrecen al asignarlas a productos.',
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

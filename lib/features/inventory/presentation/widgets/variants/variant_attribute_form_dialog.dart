import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/variant_attribute.dart';

/// Diálogo adaptativo para crear o editar un atributo global de variante
/// (ej. Color, Talla, Tipo, Medida).
Future<bool?> showVariantAttributeFormDialog({
  required BuildContext context,
  VariantAttribute? initialAttribute,
  required Future<String?> Function({
    required String name,
    String? description,
    required List<String> initialValues,
    required bool isActive,
  })
  onSave,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _VariantAttributeFormDialog(
      initialAttribute: initialAttribute,
      onSave: onSave,
    ),
  );
}

class _VariantAttributeFormDialog extends StatefulWidget {
  const _VariantAttributeFormDialog({
    this.initialAttribute,
    required this.onSave,
  });

  final VariantAttribute? initialAttribute;
  final Future<String?> Function({
    required String name,
    String? description,
    required List<String> initialValues,
    required bool isActive,
  })
  onSave;

  @override
  State<_VariantAttributeFormDialog> createState() =>
      _VariantAttributeFormDialogState();
}

class _VariantAttributeFormDialogState
    extends State<_VariantAttributeFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  final TextEditingController _valuesController = TextEditingController();
  late bool _isActive;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isEditing => widget.initialAttribute != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialAttribute?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.initialAttribute?.description ?? '',
    );
    _isActive = widget.initialAttribute?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _valuesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final initialValues = _isEditing
        ? const <String>[]
        : _valuesController.text
              .split(',')
              .map((v) => v.trim())
              .where((v) => v.isNotEmpty)
              .toList(growable: false);
    final error = await widget.onSave(
      name: _nameController.text,
      description: _descriptionController.text,
      initialValues: initialValues,
      isActive: _isActive,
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
      title: _isEditing ? 'Editar atributo' : 'Nuevo atributo de variante',
      confirmText: _isEditing ? 'Guardar cambios' : 'Crear atributo',
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onConfirm: _submit,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                labelText: 'Nombre del atributo',
                hintText: 'Ej. Color, Talla, Tipo, Medida',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Ingresa el nombre del atributo.'
                  : null,
            ),
            const SizedBox(height: AppInsets.lg),
            TextFormField(
              controller: _descriptionController,
              maxLength: 120,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Breve guía de uso para este atributo.',
              ),
            ),
            if (!_isEditing) ...[
              const SizedBox(height: AppInsets.sm),
              TextFormField(
                controller: _valuesController,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Valores iniciales (opcional)',
                  hintText: 'Ej. Abierta, Cerrada, Ajustable',
                  helperText: 'Separa varios valores con coma.',
                ),
              ),
            ],
            if (_isEditing) ...[
              const SizedBox(height: AppInsets.sm),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Atributo activo'),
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

/// Diálogo ligero para agregar o editar un valor dentro de un atributo.
Future<bool?> showVariantValueFormDialog({
  required BuildContext context,
  required String attributeName,
  VariantAttributeValue? initialValue,
  required Future<String?> Function(String name, bool isActive) onSave,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _VariantValueFormDialog(
      attributeName: attributeName,
      initialValue: initialValue,
      onSave: onSave,
    ),
  );
}

class _VariantValueFormDialog extends StatefulWidget {
  const _VariantValueFormDialog({
    required this.attributeName,
    this.initialValue,
    required this.onSave,
  });

  final String attributeName;
  final VariantAttributeValue? initialValue;
  final Future<String?> Function(String name, bool isActive) onSave;

  @override
  State<_VariantValueFormDialog> createState() =>
      _VariantValueFormDialogState();
}

class _VariantValueFormDialogState extends State<_VariantValueFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late bool _isActive;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isEditing => widget.initialValue != null;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialValue?.name ?? '',
    );
    _isActive = widget.initialValue?.isActive ?? true;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await widget.onSave(_nameController.text, _isActive);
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
      title: _isEditing
          ? 'Editar valor de ${widget.attributeName}'
          : 'Nuevo valor para ${widget.attributeName}',
      confirmText: _isEditing ? 'Guardar' : 'Agregar',
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onConfirm: _submit,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Valor',
                hintText: 'Ej. Negro, Grande, Abierta, 25x35',
              ),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? 'Ingresa el nombre del valor.'
                  : null,
            ),
            if (_isEditing) ...[
              const SizedBox(height: AppInsets.sm),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: const Text('Valor activo'),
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

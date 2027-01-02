import 'package:material_ui/material_ui.dart';

import '../../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../../core/presentation/sheets/app_bottom_sheet.dart';
import '../../../../../core/theme/app_tokens.dart';
import '../../../domain/entities/expense_category.dart';
import '../../../domain/utils/expense_category_code_generator.dart';

/// Formulario adaptativo para crear o editar una categoría de gasto.
Future<bool?> showExpenseCategoryFormDialog({
  required BuildContext context,
  ExpenseCategory? initialCategory,
  List<String> existingCodes = const [],
  required Future<String?> Function(
    String name,
    String code,
    String? description,
    bool isActive,
  )
  onSave,
}) {
  return showAppBottomSheet<bool>(
    context: context,
    builder: (_) => _ExpenseCategoryFormDialog(
      initialCategory: initialCategory,
      existingCodes: existingCodes,
      onSave: onSave,
    ),
  );
}

class _ExpenseCategoryFormDialog extends StatefulWidget {
  const _ExpenseCategoryFormDialog({
    this.initialCategory,
    required this.existingCodes,
    required this.onSave,
  });

  final ExpenseCategory? initialCategory;
  final List<String> existingCodes;
  final Future<String?> Function(
    String name,
    String code,
    String? description,
    bool isActive,
  )
  onSave;

  @override
  State<_ExpenseCategoryFormDialog> createState() =>
      _ExpenseCategoryFormDialogState();
}

class _ExpenseCategoryFormDialogState
    extends State<_ExpenseCategoryFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;
  late final TextEditingController _codeController;
  late final int _sequenceNumber;
  late bool _isActive;
  bool _userEditedCode = false;
  bool _hasCodeCollision = false;
  bool _isSubmitting = false;
  String? _errorMessage;

  bool get _isEditing => widget.initialCategory != null;

  @override
  void initState() {
    super.initState();
    _sequenceNumber = ExpenseCategoryCodeGenerator.nextGlobalSequence(
      widget.existingCodes,
    );
    _nameController = TextEditingController(
      text: widget.initialCategory?.name ?? '',
    );
    _descriptionController = TextEditingController(
      text: widget.initialCategory?.description ?? '',
    );
    _codeController = TextEditingController(
      text: _isEditing
          ? widget.initialCategory!.code
          : ExpenseCategoryCodeGenerator.formatSequence(_sequenceNumber),
    );
    _isActive = widget.initialCategory?.isActive ?? true;

    if (!_isEditing) {
      _nameController.addListener(_syncCodeFromName);
    }
  }

  @override
  void dispose() {
    if (!_isEditing) {
      _nameController.removeListener(_syncCodeFromName);
    }
    _nameController.dispose();
    _descriptionController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _syncCodeFromName() {
    if (_userEditedCode) return;
    final suggestion = ExpenseCategoryCodeGenerator.suggestCode(
      name: _nameController.text,
      sequenceNumber: _sequenceNumber,
      existingCodes: widget.existingCodes,
    );
    if (_codeController.text != suggestion.code) {
      _codeController.value = TextEditingValue(
        text: suggestion.code,
        selection: TextSelection.collapsed(offset: suggestion.code.length),
      );
    }
    if (_hasCodeCollision != suggestion.hasCollision) {
      setState(() => _hasCodeCollision = suggestion.hasCollision);
    }
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });
    final error = await widget.onSave(
      _nameController.text,
      _codeController.text,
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
    final codeHelper = _hasCodeCollision
        ? 'Ese código ya está ocupado. Agrega una letra más o ajusta la referencia.'
        : _isEditing
        ? 'Se guarda en mayúsculas y debe ser único.'
        : 'Se genera automáticamente al escribir el nombre; puedes editarlo si lo deseas.';

    return AppModalLayout(
      title: _isEditing
          ? 'Editar categoría de gasto'
          : 'Nueva categoría de gasto',
      confirmText: _isEditing ? 'Guardar cambios' : 'Crear categoría',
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
                labelText: 'Nombre de la categoría',
                hintText: 'Ej. Insumos, Transporte, Servicios',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ingresa un nombre para la categoría.';
                }
                return null;
              },
            ),
            const SizedBox(height: AppInsets.lg),
            TextFormField(
              controller: _descriptionController,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.next,
              maxLength: 120,
              maxLines: 2,
              minLines: 1,
              enabled: !_isSubmitting,
              decoration: const InputDecoration(
                labelText: 'Descripción (opcional)',
                hintText: 'Ej. Combustible, fletes y viáticos',
                helperText:
                    'Ayuda a identificar qué gastos incluir en esta categoría.',
                helperMaxLines: 2,
              ),
            ),
            const SizedBox(height: AppInsets.lg),
            TextFormField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.done,
              onChanged: (value) {
                if (!_isEditing) {
                  _userEditedCode = value.trim().isNotEmpty;
                  if (_hasCodeCollision) {
                    setState(() => _hasCodeCollision = false);
                  }
                }
              },
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Código',
                hintText: 'Ej. INS-001',
                helperText: codeHelper,
                helperMaxLines: 2,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'El código de la categoría es obligatorio.';
                }
                return null;
              },
            ),
            if (_isEditing) ...[
              const SizedBox(height: AppInsets.lg),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Categoría activa'),
                subtitle: const Text(
                  'Las categorías inactivas se ocultan al registrar gastos.',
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

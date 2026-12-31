import 'package:material_ui/material_ui.dart';

import '../../../../core/presentation/dialogs/app_dialog.dart';
import '../../../../core/theme/app_tokens.dart';
import '../../domain/entities/service_point.dart';

/// Diálogo estándar (`AppDialog`) para editar el nombre de un Punto de Servicio.
Future<bool?> showRenameServicePointDialog({
  required BuildContext context,
  required ServicePoint servicePoint,
  required Future<String?> Function(String newName) onSave,
}) {
  return showAppDialog<bool>(
    context: context,
    builder: (_) =>
        _RenameServicePointDialog(servicePoint: servicePoint, onSave: onSave),
  );
}

class _RenameServicePointDialog extends StatefulWidget {
  const _RenameServicePointDialog({
    required this.servicePoint,
    required this.onSave,
  });

  final ServicePoint servicePoint;
  final Future<String?> Function(String newName) onSave;

  @override
  State<_RenameServicePointDialog> createState() =>
      _RenameServicePointDialogState();
}

class _RenameServicePointDialogState extends State<_RenameServicePointDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  bool _isSubmitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.servicePoint.name);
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
    final error = await widget.onSave(_nameController.text);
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
    return AppDialog(
      title: 'Editar nombre del punto',
      confirmText: 'Guardar',
      maxWidth: AppLayout.compactMaxWidth,
      isSubmitting: _isSubmitting,
      errorMessage: _errorMessage,
      onConfirm: _submit,
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _nameController,
          autofocus: true,
          enabled: !_isSubmitting,
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _submit(),
          decoration: const InputDecoration(
            labelText: 'Nombre del punto de servicio',
            hintText: 'Ej. Feria Sábado, Local Centro',
          ),
          validator: (value) => (value == null || value.trim().isEmpty)
              ? 'Ingresa el nombre del punto de servicio.'
              : null,
        ),
      ),
    );
  }
}

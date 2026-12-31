import 'package:material_ui/material_ui.dart';

import 'app_dialog.dart';

/// Diálogo de confirmación estándar para acciones sensibles o irreversibles,
/// construido sobre [AppDialog].
Future<bool> showAppConfirmDialog({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  String cancelLabel = 'Cancelar',
  bool isDestructive = false,
}) async {
  final confirmed = await showAppDialog<bool>(
    context: context,
    builder: (dialogContext) => AppDialog(
      title: title,
      maxWidth: 460,
      cancelText: cancelLabel,
      confirmText: confirmLabel,
      isDestructive: isDestructive,
      onCancel: () => Navigator.of(dialogContext).pop(false),
      onConfirm: () => Navigator.of(dialogContext).pop(true),
      content: Text(
        message,
        style: Theme.of(dialogContext).textTheme.bodyMedium,
      ),
    ),
  );
  return confirmed ?? false;
}

import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/responsive.dart';
import '../dialogs/app_dialog.dart';

/// Contenedor modal adaptativo:
/// - En móvil o pantallas bajas (`isCompact`): BottomSheet con drag handle y `useRootNavigator: true`.
/// - En tablet/escritorio: Diálogo modal centrado con proporciones estándar.
Future<T?> showAppBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
}) {
  if (!context.isCompact) {
    return showDialog<T>(
      context: context,
      useRootNavigator: true,
      builder: (dialogContext) => Dialog(
        backgroundColor:
            Theme.of(dialogContext).cardTheme.color ??
            Theme.of(dialogContext).colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.dialog),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minWidth: 280,
            maxWidth: AppLayout.compactMaxWidth,
            maxHeight: 680,
          ),
          child: builder(dialogContext),
        ),
      ),
    );
  }

  return showModalBottomSheet<T>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (sheetContext) => Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.9,
        ),
        child: AppModalScope(isBottomSheet: true, child: builder(sheetContext)),
      ),
    ),
  );
}

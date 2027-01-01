import 'package:material_ui/material_ui.dart';

import '../../theme/app_tokens.dart';
import '../../utils/responsive.dart';

/// Scope interno para que [AppModalLayout] sepa automáticamente si se renderiza
/// dentro de un `BottomSheet` móvil (sin botón `×` ni `Cancelar`) o en un `Dialog`.
class AppModalScope extends InheritedWidget {
  const AppModalScope({
    super.key,
    required this.isBottomSheet,
    required super.child,
  });

  final bool isBottomSheet;

  static bool isBottomSheetOf(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<AppModalScope>()
            ?.isBottomSheet ??
        false;
  }

  @override
  bool updateShouldNotify(AppModalScope oldWidget) =>
      isBottomSheet != oldWidget.isBottomSheet;
}

/// Muestra un diálogo estándar de Stoko usando `rootNavigator: true`.
/// Si [fullScreenOnMobile] es `true` y la pantalla es compacta (`isCompact`),
/// abre una vista a pantalla completa (`fullscreenDialog: true`).
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool fullScreenOnMobile = false,
}) {
  if (fullScreenOnMobile && context.isCompact) {
    return Navigator.of(
      context,
      rootNavigator: true,
    ).push<T>(MaterialPageRoute<T>(fullscreenDialog: true, builder: builder));
  }
  return showDialog<T>(
    context: context,
    useRootNavigator: true,
    builder: builder,
  );
}

/// Estructura estándar reutilizable para diálogos y hojas modales de Stoko:
/// - **Dialog (escritorio o `AppDialog`):** header con título, subtítulo opcional y botón `×`,
///   cuerpo desplazable (con banner de error opcional) y footer con `Cancelar` + acción principal.
/// - **BottomSheet móvil (`AppModalScope.isBottomSheet`):** header sin botón `×` y footer
///   solo con la acción principal a ancho completo (se cierra deslizando o tocando afuera).
class AppModalLayout extends StatelessWidget {
  const AppModalLayout({
    super.key,
    required this.title,
    this.subtitle,
    required this.content,
    this.errorMessage,
    this.onCancel,
    this.cancelText = 'Cancelar',
    this.onConfirm,
    this.confirmText = 'Confirmar',
    this.confirmIcon,
    this.isDestructive = false,
    this.isSubmitting = false,
    this.showFooter = true,
    this.headerAction,
  });

  final String title;
  final String? subtitle;
  final Widget content;
  final String? errorMessage;
  final VoidCallback? onCancel;
  final String cancelText;
  final VoidCallback? onConfirm;
  final String confirmText;
  final IconData? confirmIcon;
  final bool isDestructive;
  final bool isSubmitting;
  final bool showFooter;
  final Widget? headerAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isBottomSheet = AppModalScope.isBottomSheetOf(context);
    final closeAction = isSubmitting
        ? null
        : (onCancel ?? () => Navigator.of(context).pop());

    final confirmStyle = isDestructive
        ? FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          )
        : null;

    final confirmChild = isSubmitting
        ? const SizedBox(
            height: 20,
            width: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(confirmText);

    final primaryButton = (confirmIcon != null && !isSubmitting)
        ? FilledButton.icon(
            style: confirmStyle,
            onPressed: onConfirm,
            icon: Icon(confirmIcon, size: 18),
            label: confirmChild,
          )
        : FilledButton(
            style: confirmStyle,
            onPressed: isSubmitting ? null : onConfirm,
            child: confirmChild,
          );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            AppInsets.lg,
            isBottomSheet ? AppInsets.xs : AppInsets.md,
            isBottomSheet ? AppInsets.lg : AppInsets.sm,
            AppInsets.md,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (subtitle != null && subtitle!.isNotEmpty) ...[
                      const SizedBox(height: AppInsets.xs),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              if (headerAction != null) ...[
                const SizedBox(width: AppInsets.xs),
                headerAction!,
              ],
              if (!isBottomSheet)
                IconButton(
                  tooltip: 'Cerrar',
                  onPressed: closeAction,
                  icon: const Icon(Icons.close_rounded),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppInsets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (errorMessage != null && errorMessage!.isNotEmpty) ...[
                  _ModalErrorBanner(message: errorMessage!),
                  const SizedBox(height: AppInsets.lg),
                ],
                content,
              ],
            ),
          ),
        ),
        if (showFooter) ...[
          const Divider(height: 1),
          Padding(
            padding: const EdgeInsets.all(AppInsets.lg),
            child: isBottomSheet
                ? SizedBox(width: double.infinity, child: primaryButton)
                : Wrap(
                    alignment: WrapAlignment.end,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: AppInsets.sm,
                    runSpacing: AppInsets.sm,
                    children: [
                      OutlinedButton(
                        onPressed: closeAction,
                        child: Text(cancelText),
                      ),
                      primaryButton,
                    ],
                  ),
          ),
        ],
      ],
    );
  }
}

/// Diálogo estándar unificado de Stoko (sirve tanto para diálogos cortos como para formularios).
/// Con [fullScreenOnMobile] en `true`, usa pantalla completa con `AppBar` en móvil
/// y diálogo modal con [AppModalLayout] en tablet/escritorio.
class AppDialog extends StatelessWidget {
  const AppDialog({
    super.key,
    required this.title,
    this.subtitle,
    required this.content,
    this.errorMessage,
    this.maxWidth = 480,
    this.maxHeight = 680,
    this.onCancel,
    this.cancelText = 'Cancelar',
    this.onConfirm,
    this.confirmText = 'Confirmar',
    this.confirmIcon,
    this.isDestructive = false,
    this.isSubmitting = false,
    this.showFooter = true,
    this.fullScreenOnMobile = false,
  });

  final String title;
  final String? subtitle;
  final Widget content;
  final String? errorMessage;
  final double maxWidth;
  final double maxHeight;
  final VoidCallback? onCancel;
  final String cancelText;
  final VoidCallback? onConfirm;
  final String confirmText;
  final IconData? confirmIcon;
  final bool isDestructive;
  final bool isSubmitting;
  final bool showFooter;
  final bool fullScreenOnMobile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final closeAction = isSubmitting
        ? null
        : (onCancel ?? () => Navigator.of(context).pop());

    if (fullScreenOnMobile && context.isCompact) {
      return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: 'Cerrar',
            onPressed: closeAction,
            icon: const Icon(Icons.close_rounded),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title),
              if (subtitle != null && subtitle!.isNotEmpty)
                Text(
                  subtitle!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: closeAction, child: Text(cancelText)),
          ],
          bottom: const PreferredSize(
            preferredSize: Size.fromHeight(1),
            child: Divider(height: 1),
          ),
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(AppInsets.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (errorMessage != null && errorMessage!.isNotEmpty) ...[
                        _ModalErrorBanner(message: errorMessage!),
                        const SizedBox(height: AppInsets.lg),
                      ],
                      content,
                    ],
                  ),
                ),
              ),
              if (showFooter) ...[
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.all(AppInsets.lg),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: isSubmitting ? null : onConfirm,
                      child: isSubmitting
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(confirmText),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return Dialog(
      backgroundColor: theme.cardTheme.color ?? colors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadii.dialog),
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: 280,
          maxWidth: maxWidth,
          maxHeight: maxHeight,
        ),
        child: AppModalLayout(
          title: title,
          subtitle: subtitle,
          content: content,
          errorMessage: errorMessage,
          onCancel: onCancel,
          cancelText: cancelText,
          onConfirm: onConfirm,
          confirmText: confirmText,
          confirmIcon: confirmIcon,
          isDestructive: isDestructive,
          isSubmitting: isSubmitting,
          showFooter: showFooter,
        ),
      ),
    );
  }
}

class _ModalErrorBanner extends StatelessWidget {
  const _ModalErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(AppInsets.md),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(AppRadii.field),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: colors.error),
          const SizedBox(width: AppInsets.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

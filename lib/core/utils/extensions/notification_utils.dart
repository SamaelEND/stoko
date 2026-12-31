import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import '../../theme/app_custom_colors.dart';
import '../../theme/app_tokens.dart';
import '../responsive.dart';

/// Notificaciones visuales adaptativas para toda la aplicación:
/// - En móvil o pantallas bajas (`isShort`): [SnackBar] flotante en la parte
///   superior de la pantalla (para no tapar la barra de navegación ni el FAB).
/// - En tablet, escritorio y monitor: toast [toastification] arriba a la derecha.
///
/// Usa automáticamente los colores semánticos de [AppCustomColors] y `colorScheme`.
extension NotificationUtils on BuildContext {
  /// Notificación de operación exitosa.
  void showNotificationSuccess({
    required String message,
    String title = 'Éxito',
  }) {
    _showAdaptiveNotification(
      title: title,
      message: message,
      type: ToastificationType.success,
      icon: Icons.check_circle_rounded,
    );
  }

  /// Notificación de error o fallo.
  void showNotificationError({
    required String message,
    String title = 'Error',
  }) {
    _showAdaptiveNotification(
      title: title,
      message: message,
      type: ToastificationType.error,
      icon: Icons.error_rounded,
    );
  }

  /// Notificación informativa.
  void showNotificationInfo({
    required String message,
    String title = 'Información',
  }) {
    _showAdaptiveNotification(
      title: title,
      message: message,
      type: ToastificationType.info,
      icon: Icons.info_rounded,
    );
  }

  /// Notificación de advertencia o precaución.
  void showNotificationWarning({
    required String message,
    String title = 'Advertencia',
  }) {
    _showAdaptiveNotification(
      title: title,
      message: message,
      type: ToastificationType.warning,
      icon: Icons.warning_rounded,
    );
  }

  /// Resuelve el color semántico de acento desde el tema activo.
  Color _resolveAccentColor(ToastificationType type) {
    final scheme = Theme.of(this).colorScheme;
    final custom = customColors;

    return switch (type) {
      ToastificationType.success => custom.feedbackSuccess,
      ToastificationType.error => custom.feedbackError,
      ToastificationType.info => custom.feedbackInfo,
      ToastificationType.warning => custom.feedbackWarning,
      _ => scheme.primary,
    };
  }

  /// Despacha SnackBar superior en móvil/pantallas bajas o toast en escritorio.
  void _showAdaptiveNotification({
    required String title,
    required String message,
    required ToastificationType type,
    required IconData icon,
  }) {
    final accentColor = _resolveAccentColor(type);
    final useSnackBar = screenClass == ScreenClass.mobile || isShort;

    if (useSnackBar) {
      final messenger = ScaffoldMessenger.maybeOf(this);
      if (messenger != null) {
        final mediaSize = MediaQuery.sizeOf(this);
        final mediaPadding = MediaQuery.paddingOf(this);
        // Posiciona el SnackBar flotante en la parte superior para no obstruir
        // la NavigationBar ni el FAB inferior.
        final bottomMargin =
            (mediaSize.height - mediaPadding.top - mediaPadding.bottom - 132)
                .clamp(AppInsets.lg, mediaSize.height);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            dismissDirection: DismissDirection.up,
            duration: const Duration(seconds: 3),
            margin: EdgeInsets.only(
              left: AppInsets.lg,
              right: AppInsets.lg,
              bottom: bottomMargin,
            ),
            content: Row(
              children: [
                Icon(icon, color: accentColor, size: 22),
                const SizedBox(width: AppInsets.sm),
                Expanded(child: Text(message)),
              ],
            ),
          ),
        );
        return;
      }
    }

    _showToast(
      title: title,
      message: message,
      type: type,
      icon: icon,
      accentColor: accentColor,
    );
  }

  /// Renderiza el toast en la esquina superior derecha usando tokens del tema.
  void _showToast({
    required String title,
    required String message,
    required ToastificationType type,
    required IconData icon,
    required Color accentColor,
  }) {
    final theme = Theme.of(this);
    final scheme = theme.colorScheme;
    final themeText = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;

    toastification.show(
      context: this,
      type: type,
      style: ToastificationStyle.flat,
      autoCloseDuration: const Duration(seconds: 3),
      alignment: Alignment.topRight,
      primaryColor: accentColor,
      backgroundColor: scheme.surface,
      foregroundColor: scheme.onSurface,
      borderRadius: BorderRadius.circular(AppRadii.card),
      padding: const EdgeInsets.symmetric(
        horizontal: AppInsets.lg,
        vertical: AppInsets.md,
      ),
      borderSide: BorderSide(
        color: scheme.outlineVariant.withValues(alpha: 0.4),
        width: 1,
      ),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: scheme.shadow.withValues(alpha: isDark ? 0.3 : 0.08),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
      title: Text(
        title,
        style: themeText.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: scheme.onSurface,
        ),
      ),
      description: Text(
        message,
        style: themeText.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
      ),
      icon: Icon(icon, color: accentColor, size: 24),
      showProgressBar: true,
    );
  }
}

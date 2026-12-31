import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import '../../theme/app_custom_colors.dart';
import '../../theme/app_tokens.dart';
import '../responsive.dart';

/// Altura estándar de `NavigationBar` en Material 3 cuando no se sobreescribe.
const double _kDefaultNavigationBarHeight = 80;

/// Registro ligero de cabeceras (`AppPageHeader`) activas para calcular dónde
/// termina la barra superior visible y posicionar notificaciones debajo de ella.
final class NotificationHeaderRegistry {
  NotificationHeaderRegistry._();

  static final Set<BuildContext> _headers = <BuildContext>{};
  static double? _lastHeaderBottom;

  /// Registra el contexto de un `AppPageHeader` al montarse.
  static void register(BuildContext context) => _headers.add(context);

  /// Elimina el contexto de un `AppPageHeader` al desmontarse.
  static void unregister(BuildContext context) => _headers.remove(context);

  /// Devuelve el último borde inferior calculado o lo resuelve desde [context].
  static double resolveForOverlay(BuildContext context) {
    final current = _findVisibleHeaderBottom(context);
    if (current != null) return current;
    final cached = _lastHeaderBottom;
    if (cached != null) return cached;
    return MediaQuery.paddingOf(context).top + kToolbarHeight;
  }

  /// Calcula la coordenada `Y` global donde termina el `AppBar` o
  /// `AppPageHeader` visible en pantalla, con respaldo seguro si no hay ambos.
  static double resolveHeaderBottom(BuildContext context) {
    final mediaPadding = MediaQuery.paddingOf(context);
    double? resolvedBottom;

    // 1. Si el Scaffold ancestro tiene AppBar, usamos su altura real.
    final scaffold = Scaffold.maybeOf(context);
    final appBarHeight = scaffold?.appBarMaxHeight;
    if (scaffold != null && appBarHeight != null && appBarHeight > 0) {
      final scaffoldBox = scaffold.context.findRenderObject() as RenderBox?;
      final scaffoldTop = scaffoldBox != null && scaffoldBox.hasSize
          ? scaffoldBox.localToGlobal(Offset.zero).dy
          : 0.0;
      resolvedBottom = scaffoldTop + appBarHeight;
    }

    // 2. Si existe un AppPageHeader visible en la ruta actual, consideramos su borde inferior.
    final pageHeaderBottom = _findVisibleHeaderBottom(context);
    if (pageHeaderBottom != null) {
      resolvedBottom = resolvedBottom == null
          ? pageHeaderBottom
          : math.max(resolvedBottom, pageHeaderBottom);
    }

    final result = resolvedBottom ?? (mediaPadding.top + kToolbarHeight);
    _lastHeaderBottom = result;
    return result;
  }

  static double? _findVisibleHeaderBottom(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    double? maxBottom;

    _headers.removeWhere((headerContext) => !headerContext.mounted);
    for (final headerContext in _headers) {
      final route = ModalRoute.of(headerContext);
      if (route != null && !route.isCurrent) continue;
      final renderObject = headerContext.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) continue;
      final size = renderObject.size;
      if (size.width <= 0 || size.height <= 0) continue;
      final topLeft = renderObject.localToGlobal(Offset.zero);
      final bottom = topLeft.dy + size.height;
      if (bottom <= 0 || topLeft.dy >= screenHeight) continue;
      maxBottom = maxBottom == null ? bottom : math.max(maxBottom, bottom);
    }
    return maxBottom;
  }
}

/// Margen dinámico para el overlay de [toastification] que posiciona los toasts
/// debajo del `AppBar` o `AppPageHeader`, apilándolos hacia abajo.
EdgeInsetsGeometry notificationToastMarginBuilder(
  BuildContext context,
  AlignmentGeometry alignment,
) {
  final y = alignment.resolve(Directionality.of(context)).y;
  if (y <= -0.5) {
    final viewPaddingTop = MediaQuery.viewPaddingOf(context).top;
    final headerBottom = NotificationHeaderRegistry.resolveForOverlay(context);
    // ToastificationManager suma MediaQuery.viewPadding al margen devuelto.
    final topMargin = (headerBottom - viewPaddingTop + AppInsets.sm).clamp(
      AppInsets.md,
      double.infinity,
    );
    return EdgeInsets.only(top: topMargin);
  }
  if (y >= 0.5) {
    return const EdgeInsets.only(bottom: AppInsets.md);
  }
  return EdgeInsets.zero;
}

/// Configuración global de [ToastificationWrapper] para Stoko.
const ToastificationConfig stokoToastificationConfig = ToastificationConfig(
  marginBuilder: notificationToastMarginBuilder,
);

/// Notificaciones visuales adaptativas para toda la aplicación:
/// - En móvil o pantallas bajas (`isShort`): [SnackBar] flotante debajo del
///   `AppBar` o `AppPageHeader` (sin tapar la cabecera, la navegación inferior ni el FAB).
/// - En tablet, escritorio y monitor: toast [toastification] arriba a la derecha,
///   siempre debajo del `AppBar` o `AppPageHeader`.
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

  /// Despacha SnackBar debajo de la cabecera en móvil/pantallas bajas o toast en escritorio.
  void _showAdaptiveNotification({
    required String title,
    required String message,
    required ToastificationType type,
    required IconData icon,
  }) {
    final accentColor = _resolveAccentColor(type);
    final headerBottom = NotificationHeaderRegistry.resolveHeaderBottom(this);
    final useSnackBar = screenClass == ScreenClass.mobile || isShort;

    if (useSnackBar) {
      final messenger = ScaffoldMessenger.maybeOf(this);
      if (messenger != null) {
        final bottomMargin = _computeSnackBarBottomMargin(
          message: message,
          headerBottom: headerBottom,
        );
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
      headerBottom: headerBottom,
    );
  }

  /// Calcula el `margin.bottom` exacto para que el borde superior del [SnackBar]
  /// quede debajo de [headerBottom] y nunca invada el `AppBar` o `AppPageHeader`.
  double _computeSnackBarBottomMargin({
    required String message,
    required double headerBottom,
  }) {
    final mediaSize = MediaQuery.sizeOf(this);
    final mediaPadding = MediaQuery.paddingOf(this);
    final viewInsets = MediaQuery.viewInsetsOf(this);
    final scaffold = Scaffold.maybeOf(this);
    final scaffoldBox = scaffold?.context.findRenderObject() as RenderBox?;
    final scaffoldBottom = scaffoldBox != null && scaffoldBox.hasSize
        ? scaffoldBox.localToGlobal(Offset(0, scaffoldBox.size.height)).dy
        : mediaSize.height;

    final hasBottomNav = scaffold?.widget.bottomNavigationBar != null;
    final bottomNavHeight = hasBottomNav
        ? (Theme.of(this).navigationBarTheme.height ??
              _kDefaultNavigationBarHeight)
        : 0.0;
    final slotBottom =
        scaffoldBottom -
        bottomNavHeight -
        math.max(mediaPadding.bottom, viewInsets.bottom);

    final targetTop = headerBottom + AppInsets.sm;
    final estimatedHeight = _estimateSnackBarHeight(message, mediaSize.width);
    final availableHeight = math.max(AppInsets.lg, slotBottom - targetTop);

    return (slotBottom - targetTop - estimatedHeight).clamp(
      AppInsets.lg,
      availableHeight,
    );
  }

  /// Estima la altura real del [SnackBar] considerando texto multilínea y escalado.
  double _estimateSnackBarHeight(String message, double screenWidth) {
    final theme = Theme.of(this);
    final textStyle =
        theme.snackBarTheme.contentTextStyle ??
        theme.textTheme.bodyMedium ??
        const TextStyle(fontSize: 14);
    // Ancho útil del texto descontando márgenes externos, padding interno e ícono.
    final textMaxWidth = (screenWidth - (AppInsets.lg * 2) - 32 - 30).clamp(
      80.0,
      double.infinity,
    );
    final painter = TextPainter(
      text: TextSpan(text: message, style: textStyle),
      textDirection: Directionality.of(this),
      textScaler: MediaQuery.textScalerOf(this),
    )..layout(maxWidth: textMaxWidth);

    final contentHeight = math.max(painter.height, 22.0);
    return math.max(contentHeight + 28.0, 48.0);
  }

  /// Renderiza el toast debajo de la cabecera en la esquina superior derecha.
  void _showToast({
    required String title,
    required String message,
    required ToastificationType type,
    required IconData icon,
    required Color accentColor,
    required double headerBottom,
  }) {
    final theme = Theme.of(this);
    final scheme = theme.colorScheme;
    final themeText = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final hasCustomConfig =
        ToastificationConfigProvider.maybeOf(this)?.config.marginBuilder ==
        notificationToastMarginBuilder;
    final viewPaddingTop = MediaQuery.viewPaddingOf(this).top;
    // Si ToastificationWrapper usa el marginBuilder por defecto (top: 12),
    // aplicamos el desplazamiento restante directamente en el toast.
    final fallbackMargin = hasCustomConfig
        ? null
        : EdgeInsets.fromLTRB(
            AppInsets.md,
            (headerBottom - viewPaddingTop - 12 + AppInsets.sm).clamp(
              AppInsets.sm,
              double.infinity,
            ),
            AppInsets.md,
            AppInsets.xs,
          );

    toastification.show(
      context: this,
      type: type,
      style: ToastificationStyle.flat,
      autoCloseDuration: const Duration(seconds: 3),
      alignment: Alignment.topRight,
      margin: fallbackMargin,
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

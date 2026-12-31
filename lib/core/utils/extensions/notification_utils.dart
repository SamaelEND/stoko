import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:toastification/toastification.dart';

import '../../theme/app_custom_colors.dart';
import '../../theme/app_tokens.dart';
import '../responsive.dart';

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

  /// Devuelve el borde inferior visible para el overlay de notificaciones.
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
    final viewPaddingTop = MediaQuery.viewPaddingOf(context).top;
    double? resolvedBottom;

    // 1. Recorremos todos los Scaffolds ancestros (no solo el más cercano) para
    // detectar el AppBar del shell padre (ej. SettingsView envolviendo BackupView).
    double? findAncestorAppBarBottom(BuildContext ctx) {
      double? maxAppBarBottom;
      void inspectScaffold(ScaffoldState scaffold) {
        final appBarHeight = scaffold.appBarMaxHeight;
        if (appBarHeight == null || appBarHeight <= 0) return;
        final scaffoldBox = scaffold.context.findRenderObject() as RenderBox?;
        final scaffoldTop = scaffoldBox != null && scaffoldBox.hasSize
            ? scaffoldBox.localToGlobal(Offset.zero).dy
            : 0.0;
        final bottom = scaffoldTop + appBarHeight;
        maxAppBarBottom = maxAppBarBottom == null
            ? bottom
            : math.max(maxAppBarBottom!, bottom);
      }

      final directScaffold = Scaffold.maybeOf(ctx);
      if (directScaffold != null) inspectScaffold(directScaffold);
      ctx.visitAncestorElements((element) {
        if (element is StatefulElement && element.state is ScaffoldState) {
          inspectScaffold(element.state as ScaffoldState);
        }
        return true;
      });
      return maxAppBarBottom;
    }

    resolvedBottom = findAncestorAppBarBottom(context);

    // 2. Si existe un AppPageHeader visible, consideramos su borde inferior.
    final pageHeaderBottom = _findVisibleHeaderBottom(context);
    if (pageHeaderBottom != null) {
      resolvedBottom = resolvedBottom == null
          ? pageHeaderBottom
          : math.max(resolvedBottom, pageHeaderBottom);
    }

    // Usamos viewPaddingTop (no padding.top) porque SafeArea consume padding.top.
    final result = resolvedBottom ?? (viewPaddingTop + kToolbarHeight);
    _lastHeaderBottom = result;
    return result;
  }

  static double? _findVisibleHeaderBottom(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    double? currentRouteBottom;
    double? anyVisibleBottom;

    _headers.removeWhere((headerContext) => !headerContext.mounted);
    for (final headerContext in _headers) {
      final renderObject = headerContext.findRenderObject();
      if (renderObject is! RenderBox || !renderObject.hasSize) continue;
      final size = renderObject.size;
      if (size.width <= 0 || size.height <= 0) continue;
      final topLeft = renderObject.localToGlobal(Offset.zero);
      final bottom = topLeft.dy + size.height;
      if (bottom <= 0 || topLeft.dy >= screenHeight) continue;

      anyVisibleBottom = anyVisibleBottom == null
          ? bottom
          : math.max(anyVisibleBottom, bottom);

      final route = ModalRoute.of(headerContext);
      if (route == null || route.isCurrent) {
        currentRouteBottom = currentRouteBottom == null
            ? bottom
            : math.max(currentRouteBottom, bottom);
      }
    }
    // Si un diálogo se está cerrando y la ruta de fondo aún no es `isCurrent`,
    // usamos igualmente el header visible en el viewport.
    return currentRouteBottom ?? anyVisibleBottom;
  }
}

/// Margen dinámico para el overlay de [toastification] que ancla todas las
/// notificaciones (móvil y escritorio) debajo del `AppBar` o `AppPageHeader`.
EdgeInsetsGeometry notificationToastMarginBuilder(
  BuildContext context,
  AlignmentGeometry alignment,
) {
  final y = alignment.resolve(Directionality.of(context)).y;
  if (y <= -0.5) {
    final overlayBox = context.findRenderObject() as RenderBox?;
    final overlayTop = overlayBox != null && overlayBox.hasSize
        ? overlayBox.localToGlobal(Offset.zero).dy
        : 0.0;
    final viewPaddingTop = MediaQuery.viewPaddingOf(context).top;
    final headerBottom = NotificationHeaderRegistry.resolveForOverlay(context);
    // ToastificationManager suma MediaQuery.viewPadding al margen devuelto;
    // descontamos overlayTop + viewPaddingTop para anclar siempre a la
    // coordenada global exacta `headerBottom + AppInsets.sm`.
    final topMargin =
        (headerBottom + AppInsets.sm - overlayTop - viewPaddingTop).clamp(
          AppInsets.sm,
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
/// - `applyMediaQueryViewInsets: false` evita que el teclado abriéndose o
///   cerrándose desplace las notificaciones ancladas en la parte superior.
/// - `clipBehavior: Clip.hardEdge` garantiza que ni siquiera durante la
///   animación de entrada la notificación cruce sobre el `AppBar` o header.
const ToastificationConfig stokoToastificationConfig = ToastificationConfig(
  marginBuilder: notificationToastMarginBuilder,
  applyMediaQueryViewInsets: false,
  clipBehavior: Clip.hardEdge,
);

/// Notificaciones visuales adaptativas para toda la aplicación, siempre
/// ancladas en un overlay desde la parte superior justo debajo del `AppBar` o
/// `AppPageHeader` (independientes del teclado, `NavigationBar`, `FAB` o
/// `Scaffold` anidados):
/// - En móvil o pantallas bajas (`isShort`): banner compacto arriba al centro.
/// - En tablet, escritorio y monitor: toast completo arriba a la derecha.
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

  /// Despacha notificación anclada debajo de la cabecera en móvil y escritorio.
  void _showAdaptiveNotification({
    required String title,
    required String message,
    required ToastificationType type,
    required IconData icon,
  }) {
    final theme = Theme.of(this);
    final scheme = theme.colorScheme;
    final themeText = theme.textTheme;
    final isDark = theme.brightness == Brightness.dark;
    final accentColor = _resolveAccentColor(type);
    final isCompactMode = screenClass == ScreenClass.mobile || isShort;

    final headerBottom = NotificationHeaderRegistry.resolveHeaderBottom(this);
    final hasCustomConfig =
        ToastificationConfigProvider.maybeOf(this)?.config.marginBuilder ==
        notificationToastMarginBuilder;
    final viewPaddingTop = MediaQuery.viewPaddingOf(this).top;

    final EdgeInsetsGeometry? itemMargin;
    if (hasCustomConfig) {
      itemMargin = isCompactMode
          ? const EdgeInsets.symmetric(
              horizontal: AppInsets.lg,
              vertical: AppInsets.xs,
            )
          : null;
    } else {
      // Respaldo si ToastificationWrapper no recibió `stokoToastificationConfig`.
      final extraTop = (headerBottom - viewPaddingTop - 12 + AppInsets.sm)
          .clamp(AppInsets.sm, double.infinity);
      itemMargin = EdgeInsets.fromLTRB(
        isCompactMode ? AppInsets.lg : AppInsets.md,
        extraTop,
        isCompactMode ? AppInsets.lg : AppInsets.md,
        AppInsets.xs,
      );
    }

    // Usamos siempre el Overlay raíz de MaterialApp (y = 0) para que un
    // SafeArea alrededor de un Navigator anidado (como ShellRoute en móvil)
    // nunca duplique el viewPadding superior ni desplace la notificación.
    final rootOverlay = Overlay.maybeOf(this, rootOverlay: true);

    toastification.show(
      context: this,
      overlayState: rootOverlay,
      type: type,
      style: ToastificationStyle.flat,
      autoCloseDuration: const Duration(seconds: 3),
      alignment: isCompactMode ? Alignment.topCenter : Alignment.topRight,
      margin: itemMargin,
      primaryColor: accentColor,
      backgroundColor: isCompactMode ? scheme.inverseSurface : scheme.surface,
      foregroundColor: isCompactMode
          ? scheme.onInverseSurface
          : scheme.onSurface,
      borderRadius: BorderRadius.circular(AppRadii.card),
      padding: EdgeInsets.symmetric(
        horizontal: isCompactMode ? AppInsets.md : AppInsets.lg,
        vertical: isCompactMode ? AppInsets.sm : AppInsets.md,
      ),
      borderSide: isCompactMode
          ? BorderSide.none
          : BorderSide(
              color: scheme.outlineVariant.withValues(alpha: 0.4),
              width: 1,
            ),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: scheme.shadow.withValues(alpha: isDark ? 0.3 : 0.12),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
      title: Text(
        isCompactMode ? message : title,
        style: (isCompactMode ? themeText.bodyMedium : themeText.titleSmall)
            ?.copyWith(
              fontWeight: isCompactMode ? FontWeight.w500 : FontWeight.w600,
              color: isCompactMode ? scheme.onInverseSurface : scheme.onSurface,
            ),
      ),
      description: isCompactMode
          ? null
          : Text(
              message,
              style: themeText.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
      icon: Icon(icon, color: accentColor, size: isCompactMode ? 22 : 24),
      showProgressBar: !isCompactMode,
      dragToClose: true,
      closeOnClick: true,
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_tokens.dart';

/// Clases de tamaño de pantalla según espacio disponible (sin librerías externas).
enum ScreenClass { mobile, tabletSmall, tablet, desktop, monitor }

extension ResponsiveContext on BuildContext {
  ScreenClass get screenClass {
    final width = MediaQuery.sizeOf(this).width;
    if (width < 600) return ScreenClass.mobile;
    if (width < 840) return ScreenClass.tabletSmall;
    if (width < 1200) return ScreenClass.tablet;
    if (width < 1600) return ScreenClass.desktop;
    return ScreenClass.monitor;
  }

  bool get isShort => MediaQuery.sizeOf(this).height < 480;

  /// Modo compacto: móvil, tablet pequeña en vertical (< 840 dp) o pantallas bajas.
  bool get isCompact =>
      screenClass == ScreenClass.mobile ||
      screenClass == ScreenClass.tabletSmall ||
      isShort;

  double get pagePadding => isCompact ? AppInsets.md : AppInsets.lg;

  double get pageTopPadding => isCompact ? AppInsets.sm : AppInsets.md;

  /// Solo para ajustar interacción (hover/teclado), nunca para elegir el layout.
  bool get isDesktopPlatform => switch (defaultTargetPlatform) {
    TargetPlatform.windows ||
    TargetPlatform.macOS ||
    TargetPlatform.linux => true,
    _ => false,
  };
}

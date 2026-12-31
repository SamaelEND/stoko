import 'package:material_ui/material_ui.dart';

/// Tokens de animación y curvas estándar de Stoko.
abstract final class AppMotion {
  /// Microinteracciones rápidas: press, hover, foco (120 ms).
  static const fast = Duration(milliseconds: 120);

  /// Entradas pequeñas, chips, popovers, transiciones comunes (180 ms).
  static const normal = Duration(milliseconds: 180);

  /// Diálogos, tarjetas grandes, bottom sheets (260 ms).
  static const slow = Duration(milliseconds: 260);

  /// Curva para elementos que entran o responden a interacción.
  static const enter = Curves.easeOutCubic;

  /// Curva para elementos que salen de pantalla.
  static const exit = Curves.easeInCubic;

  /// Curva para traslaciones y cambios de tamaño/posición.
  static const move = Curves.easeInOutCubic;
}

/// Respeta la accesibilidad del sistema ('Reducir movimiento').
/// Si el usuario tiene animaciones desactivadas, retorna [Duration.zero].
Duration motion(BuildContext context, Duration duration) =>
    MediaQuery.disableAnimationsOf(context) ? Duration.zero : duration;

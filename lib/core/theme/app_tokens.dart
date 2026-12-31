/// Tokens de espaciado estándar de la aplicación (escala Material 3).
abstract final class AppInsets {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
}

/// Tokens de radios de borde estándar por tipo de componente.
abstract final class AppRadii {
  static const double chip = 8;
  static const double button = 10;
  static const double field = 12;
  static const double card = 12;
  static const double fab = 16;
  static const double dialog = 16;
  static const double sheet = 28;
  static const double pill = 999;
}

/// Tokens de dimensiones globales de layout.
abstract final class AppLayout {
  /// Ancho útil máximo de pantallas principales en `ContentBounds`.
  static const double contentMaxWidth = 1440;

  /// Ancho máximo estándar para formularios, diálogos y bottom sheets.
  static const double compactMaxWidth = 600;
}

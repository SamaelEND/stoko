import 'package:material_ui/material_ui.dart';

/// Paleta oficial de colores de Stoko (Verde Pavo + Azul Marino sobre Papel Frío y Marino Grafito).
abstract final class AppPalette {
  // Colores de marca (Verde Pavo primario + Azul Marino secundario).
  static const Color accentPrimary = Color(0xFF0F766E);
  static const Color accentPrimaryDark = Color(0xFF2DD4BF);
  static const Color accentSecondary = Color(0xFF1E3A5F);
  static const Color accentSecondaryDark = Color(0xFF7AA2C7);

  // Colores semánticos ajustados por tema (sin ámbar).
  static const Color accentSuccess = Color(0xFF15803D);
  static const Color accentSuccessDark = Color(0xFF4ADE80);
  static const Color accentWarning = Color(0xFFC25E3E);
  static const Color accentWarningDark = Color(0xFFE0896C);
  static const Color accentDanger = Color(0xFFC83E4D);
  static const Color accentDangerDark = Color(0xFFF0717E);
  static const Color accentInfo = Color(0xFF25638F);
  static const Color accentInfoDark = Color(0xFF6CB4E8);

  // Escala de superficies Light (Papel frío suave, sin blanco puro cegador).
  static const Color lightBgPrimary = Color(0xFFEDF1F5);
  static const Color lightBgSecondary = Color(0xFFF8FAFC);
  static const Color lightBgTertiary = Color(0xFFE4EBF1);
  static const Color lightTextPrimary = Color(0xFF17212B);
  static const Color lightTextSecondary = Color(0xFF546578);
  static const Color lightBorder = Color(0xFFC5D1DD);
  static const Color lightSurfaceContainerLowest = Color(0xFFFCFDFF);
  static const Color lightSurfaceContainerLow = Color(0xFFF3F6F9);
  static const Color lightSurfaceContainer = Color(0xFFEDF1F5);
  static const Color lightSurfaceContainerHigh = Color(0xFFE4EBF1);
  static const Color lightSurfaceContainerHighest = Color(0xFFD5DFE9);
  static const Color lightOutlineVariant = Color(0xFFD5DFE9);

  // Escala de superficies Dark (Marino Grafito, sin negro puro).
  static const Color darkBgPrimary = Color(0xFF141B24);
  static const Color darkBgSecondary = Color(0xFF1B2430);
  static const Color darkBgTertiary = Color(0xFF243040);
  static const Color darkTextPrimary = Color(0xFFE4ECF4);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF334358);
  static const Color darkSurfaceContainerLowest = Color(0xFF10161E);
  static const Color darkSurfaceContainerLow = Color(0xFF17202B);
  static const Color darkSurfaceContainer = Color(0xFF1B2430);
  static const Color darkSurfaceContainerHigh = Color(0xFF243040);
  static const Color darkSurfaceContainerHighest = Color(0xFF2C3A4D);
  static const Color darkOutlineVariant = Color(0xFF2C3A4D);
}

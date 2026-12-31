import 'package:material_ui/material_ui.dart';

/// Paleta oficial de colores de Stoko (claro Slate y oscuro Midnight).
abstract final class AppPalette {
  // Colores de marca.
  static const Color accentPrimary = Color(0xFF3B82F6);
  static const Color accentSecondary = Color(0xFF2563EB);

  // Colores semánticos para feedback y estados de inventario.
  static const Color accentSuccess = Color(0xFF16A34A);
  static const Color accentWarning = Color(0xFFF59E0B);
  static const Color accentDanger = Color(0xFFEF4444);
  static const Color accentInfo = Color(0xFF0EA5E9);

  // Escala de superficies Light (Slate).
  static const Color lightBgPrimary = Color(0xFFF1F5F9);
  static const Color lightBgSecondary = Color(0xFFFFFFFF);
  static const Color lightBgTertiary = Color(0xFFE2E8F0);
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFCBD5E1);
  static const Color lightSurfaceContainerLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceContainerLow = Color(0xFFF8FAFC);
  static const Color lightSurfaceContainer = Color(0xFFF1F5F9);
  static const Color lightSurfaceContainerHigh = Color(0xFFE2E8F0);
  static const Color lightSurfaceContainerHighest = Color(0xFFCBD5E1);
  static const Color lightOutlineVariant = Color(0xFFE2E8F0);

  // Escala de superficies Dark (Midnight).
  static const Color darkBgPrimary = Color(0xFF0C1220);
  static const Color darkBgSecondary = Color(0xFF131A2B);
  static const Color darkBgTertiary = Color(0xFF1C2538);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF253046);
  static const Color darkSurfaceContainerLowest = Color(0xFF0C1220);
  static const Color darkSurfaceContainerLow = Color(0xFF0F1524);
  static const Color darkSurfaceContainer = Color(0xFF131A2B);
  static const Color darkSurfaceContainerHigh = Color(0xFF1C2538);
  static const Color darkSurfaceContainerHighest = Color(0xFF253046);
  static const Color darkOutlineVariant = Color(0xFF1C2538);
}

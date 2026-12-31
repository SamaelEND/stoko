import 'package:material_ui/material_ui.dart';

import 'app_custom_colors.dart';
import 'app_palette.dart';
import 'app_text_theme.dart';
import 'app_tokens.dart';

/// Configuración Material 3 de Stoko (temas claro y oscuro).
abstract final class AppTheme {
  static const ColorScheme _lightColorScheme = ColorScheme.light(
    primary: AppPalette.accentPrimary,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFDBEAFE),
    onPrimaryContainer: Color(0xFF1E3A8A),
    secondary: AppPalette.accentSecondary,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFE0E7FF),
    onSecondaryContainer: Color(0xFF312E81),
    tertiary: AppPalette.accentSuccess,
    onTertiary: Colors.white,
    error: AppPalette.accentDanger,
    onError: Colors.white,
    errorContainer: Color(0xFFFEE2E2),
    onErrorContainer: Color(0xFF7F1D1D),
    surface: AppPalette.lightBgSecondary,
    onSurface: AppPalette.lightTextPrimary,
    surfaceContainerLowest: AppPalette.lightSurfaceContainerLowest,
    surfaceContainerLow: AppPalette.lightSurfaceContainerLow,
    surfaceContainer: AppPalette.lightSurfaceContainer,
    surfaceContainerHigh: AppPalette.lightSurfaceContainerHigh,
    surfaceContainerHighest: AppPalette.lightSurfaceContainerHighest,
    onSurfaceVariant: AppPalette.lightTextSecondary,
    outline: AppPalette.lightBorder,
    outlineVariant: AppPalette.lightOutlineVariant,
    inverseSurface: AppPalette.lightTextPrimary,
    onInverseSurface: AppPalette.lightBgSecondary,
    inversePrimary: Color(0xFF60A5FA),
  );

  static const ColorScheme _darkColorScheme = ColorScheme.dark(
    primary: AppPalette.accentPrimary,
    onPrimary: Colors.white,
    primaryContainer: Color(0xFF1E3A8A),
    onPrimaryContainer: Color(0xFFDBEAFE),
    secondary: AppPalette.accentSecondary,
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFF312E81),
    onSecondaryContainer: Color(0xFFE0E7FF),
    tertiary: AppPalette.accentSuccess,
    onTertiary: Colors.white,
    error: AppPalette.accentDanger,
    onError: Colors.white,
    errorContainer: Color(0xFF7F1D1D),
    onErrorContainer: Color(0xFFFEE2E2),
    surface: AppPalette.darkBgSecondary,
    onSurface: AppPalette.darkTextPrimary,
    surfaceContainerLowest: AppPalette.darkSurfaceContainerLowest,
    surfaceContainerLow: AppPalette.darkSurfaceContainerLow,
    surfaceContainer: AppPalette.darkSurfaceContainer,
    surfaceContainerHigh: AppPalette.darkSurfaceContainerHigh,
    surfaceContainerHighest: AppPalette.darkSurfaceContainerHighest,
    onSurfaceVariant: AppPalette.darkTextSecondary,
    outline: AppPalette.darkBorder,
    outlineVariant: AppPalette.darkOutlineVariant,
    inverseSurface: AppPalette.darkTextPrimary,
    onInverseSurface: AppPalette.darkBgSecondary,
    inversePrimary: Color(0xFF2563EB),
  );

  static ThemeData get lightTheme => _buildTheme(
    colorScheme: _lightColorScheme,
    scaffoldBackgroundColor: AppPalette.lightBgPrimary,
    bgSecondary: AppPalette.lightBgSecondary,
    bgTertiary: AppPalette.lightBgTertiary,
    outlineVariant: AppPalette.lightOutlineVariant,
    badgeAlpha: 0.12,
  );

  static ThemeData get darkTheme => _buildTheme(
    colorScheme: _darkColorScheme,
    scaffoldBackgroundColor: AppPalette.darkBgPrimary,
    bgSecondary: AppPalette.darkBgSecondary,
    bgTertiary: AppPalette.darkBgTertiary,
    outlineVariant: AppPalette.darkOutlineVariant,
    badgeAlpha: 0.22,
  );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackgroundColor,
    required Color bgSecondary,
    required Color bgTertiary,
    required Color outlineVariant,
    required double badgeAlpha,
  }) {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppRadii.button),
    );
    final fieldBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppRadii.field),
      borderSide: BorderSide(color: colorScheme.outline),
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Roboto',
      brightness: colorScheme.brightness,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      scaffoldBackgroundColor: scaffoldBackgroundColor,
      colorScheme: colorScheme,
      textTheme: colorScheme.brightness == Brightness.dark
          ? AppTextTheme.darkTheme
          : AppTextTheme.lightTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: bgSecondary,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      cardTheme: CardThemeData(
        color: bgSecondary,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: outlineVariant),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: bgSecondary,
        border: fieldBorder,
        enabledBorder: fieldBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: BorderSide(color: colorScheme.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: BorderSide(color: colorScheme.error),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppRadii.field),
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.chip),
        ),
        side: BorderSide(color: outlineVariant),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 48),
          shape: buttonShape,
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.fab),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: bgSecondary,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.dialog),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: bgSecondary,
        surfaceTintColor: Colors.transparent,
        elevation: 8,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadii.card),
          side: BorderSide(color: outlineVariant),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: TextStyle(
          color: colorScheme.onSurface,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll(bgSecondary),
          surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
          elevation: const WidgetStatePropertyAll(8),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadii.card),
              side: BorderSide(color: outlineVariant),
            ),
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: bgSecondary,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        constraints: const BoxConstraints(maxWidth: AppLayout.compactMaxWidth),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadii.sheet),
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 80,
        backgroundColor: bgSecondary,
        surfaceTintColor: Colors.transparent,
        indicatorColor: colorScheme.primaryContainer,
      ),
      navigationRailTheme: NavigationRailThemeData(
        minWidth: 80,
        backgroundColor: bgSecondary,
        indicatorColor: colorScheme.primaryContainer,
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
      extensions: <ThemeExtension<dynamic>>[
        AppCustomColors(
          feedbackSuccess: AppPalette.accentSuccess,
          feedbackSuccessBg: AppPalette.accentSuccess.withValues(
            alpha: badgeAlpha,
          ),
          feedbackWarning: AppPalette.accentWarning,
          feedbackWarningBg: AppPalette.accentWarning.withValues(
            alpha: badgeAlpha,
          ),
          feedbackError: AppPalette.accentDanger,
          feedbackErrorBg: AppPalette.accentDanger.withValues(
            alpha: badgeAlpha,
          ),
          feedbackInfo: AppPalette.accentInfo,
          feedbackInfoBg: AppPalette.accentInfo.withValues(alpha: badgeAlpha),
          borderSubtle: outlineVariant,
          bgTertiary: bgTertiary,
        ),
      ],
    );
  }
}

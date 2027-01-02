import 'package:material_ui/material_ui.dart';

import 'app_custom_colors.dart';
import 'app_palette.dart';
import 'app_text_theme.dart';
import 'app_tokens.dart';

/// Configuración Material 3 de Stoko (temas claro y oscuro).
abstract final class AppTheme {
  static const ColorScheme _lightColorScheme = ColorScheme.light(
    primary: AppPalette.accentPrimary,
    onPrimary: Color(0xFFF8FAFC),
    primaryContainer: Color(0xFFD6F0EC),
    onPrimaryContainer: Color(0xFF0A4742),
    secondary: AppPalette.accentSecondary,
    onSecondary: Color(0xFFF8FAFC),
    secondaryContainer: Color(0xFFDAE6F2),
    onSecondaryContainer: Color(0xFF132944),
    tertiary: AppPalette.accentSuccess,
    onTertiary: Color(0xFFF8FAFC),
    error: AppPalette.accentDanger,
    onError: Color(0xFFF8FAFC),
    errorContainer: Color(0xFFFCE4E7),
    onErrorContainer: Color(0xFF7A1C27),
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
    inversePrimary: AppPalette.accentPrimaryDark,
  );

  static const ColorScheme _darkColorScheme = ColorScheme.dark(
    primary: AppPalette.accentPrimaryDark,
    onPrimary: Color(0xFF082422),
    primaryContainer: Color(0xFF133836),
    onPrimaryContainer: Color(0xFFCCFBF1),
    secondary: AppPalette.accentSecondaryDark,
    onSecondary: Color(0xFF0E2033),
    secondaryContainer: Color(0xFF1E3248),
    onSecondaryContainer: Color(0xFFD6E6F5),
    tertiary: AppPalette.accentSuccessDark,
    onTertiary: Color(0xFF092814),
    error: AppPalette.accentDangerDark,
    onError: Color(0xFF3A0C12),
    errorContainer: Color(0xFF4A1920),
    onErrorContainer: Color(0xFFFFD9DD),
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
    inversePrimary: AppPalette.accentPrimary,
  );

  static ThemeData get lightTheme => _buildTheme(
    colorScheme: _lightColorScheme,
    scaffoldBackgroundColor: AppPalette.lightBgPrimary,
    bgSecondary: AppPalette.lightBgSecondary,
    bgTertiary: AppPalette.lightBgTertiary,
    outlineVariant: AppPalette.lightOutlineVariant,
    feedbackSuccess: AppPalette.accentSuccess,
    feedbackWarning: AppPalette.accentWarning,
    feedbackError: AppPalette.accentDanger,
    feedbackInfo: AppPalette.accentInfo,
    badgeAlpha: 0.12,
  );

  static ThemeData get darkTheme => _buildTheme(
    colorScheme: _darkColorScheme,
    scaffoldBackgroundColor: AppPalette.darkBgPrimary,
    bgSecondary: AppPalette.darkBgSecondary,
    bgTertiary: AppPalette.darkBgTertiary,
    outlineVariant: AppPalette.darkOutlineVariant,
    feedbackSuccess: AppPalette.accentSuccessDark,
    feedbackWarning: AppPalette.accentWarningDark,
    feedbackError: AppPalette.accentDangerDark,
    feedbackInfo: AppPalette.accentInfoDark,
    badgeAlpha: 0.18,
  );

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackgroundColor,
    required Color bgSecondary,
    required Color bgTertiary,
    required Color outlineVariant,
    required Color feedbackSuccess,
    required Color feedbackWarning,
    required Color feedbackError,
    required Color feedbackInfo,
    required double badgeAlpha,
  }) {
    const buttonShape = StadiumBorder();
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
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 18),
          elevation: 0,
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: buttonShape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 40),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          backgroundColor: bgSecondary,
          foregroundColor: colorScheme.onSurface,
          side: BorderSide(color: outlineVariant),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
          shape: buttonShape,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(0, 38),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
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
          feedbackSuccess: feedbackSuccess,
          feedbackSuccessBg: feedbackSuccess.withValues(alpha: badgeAlpha),
          feedbackWarning: feedbackWarning,
          feedbackWarningBg: feedbackWarning.withValues(alpha: badgeAlpha),
          feedbackError: feedbackError,
          feedbackErrorBg: feedbackError.withValues(alpha: badgeAlpha),
          feedbackInfo: feedbackInfo,
          feedbackInfoBg: feedbackInfo.withValues(alpha: badgeAlpha),
          borderSubtle: outlineVariant,
          bgTertiary: bgTertiary,
        ),
      ],
    );
  }
}

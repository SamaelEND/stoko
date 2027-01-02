import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Notificador global del tema activo (solo 2 modos: Claro y Oscuro).
final ValueNotifier<ThemeMode> appThemeMode = ValueNotifier<ThemeMode>(
  _platformThemeMode(),
);

const String _themeModePrefsKey = 'stoko_theme_mode';
SharedPreferences? _themePrefs;

ThemeMode _platformThemeMode() {
  final brightness =
      WidgetsBinding.instance.platformDispatcher.platformBrightness;
  return brightness == Brightness.dark ? ThemeMode.dark : ThemeMode.light;
}

/// Inicializa [appThemeMode] leyendo `SharedPreferences` o conservando el modo actual.
void initThemeMode(SharedPreferences? preferences) {
  _themePrefs = preferences;
  final rawSaved = preferences?.get(_themeModePrefsKey);
  final saved = rawSaved is String ? rawSaved : null;
  appThemeMode.value = switch (saved) {
    'light' => ThemeMode.light,
    'dark' => ThemeMode.dark,
    _ => _platformThemeMode(),
  };
}

/// Cambia el tema entre Claro y Oscuro y persiste la preferencia localmente.
Future<void> setAppThemeMode(ThemeMode mode) async {
  if (mode != ThemeMode.light && mode != ThemeMode.dark) return;
  if (appThemeMode.value != mode) {
    appThemeMode.value = mode;
  }
  await _themePrefs?.setString(
    _themeModePrefsKey,
    mode == ThemeMode.dark ? 'dark' : 'light',
  );
}

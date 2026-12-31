# core/theme

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `app_palette.dart` | Define colores de marca, semánticos y escalas Light (Slate) y Dark (Midnight). | Exclusivamente desde `app_theme.dart`. |
| `app_tokens.dart` | Define `AppInsets`, `AppRadii` y `AppLayout` como fuente única de espaciado y radios. | En todas las vistas, diálogos y widgets de UI. |
| `app_motion.dart` | Tokens de duración/curvas (`AppMotion`) y helper `motion(context, duration)` para reduce motion. | En `AppPressable` y componentes animados de UI. |
| `app_custom_colors.dart` | `ThemeExtension` con colores semánticos de feedback y bordes sutiles. | En badges, chips de estado y avisos de feedback. |
| `app_text_theme.dart` | Escala tipográfica estándar (`AppTextTheme`) basada en Roboto y Material 3. | Exclusivamente desde `app_theme.dart`. |
| `app_theme.dart` | Construye `lightTheme` y `darkTheme` Material 3 con fuente `Roboto` para la app. | En `MaterialApp` (`main.dart`) y tests de widgets. |
| `theme_controller.dart` | Notificador global (`appThemeMode`) para cambiar entre Claro y Oscuro y persistir en `SharedPreferences`. | En `main.dart`, `injection.dart` y `SettingsView`. |

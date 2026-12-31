# core/utils

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `day_filter.dart` | Filtro inmutable de un solo día calendario (`Todas`, `Hoy`, `Ayer`, fecha exacta) con soporte de zona horaria e intersección con rangos de sesiones. | En `AppDateFilterSection`, `SalesHistoryFilter` y `MovementLogTab`. |
| `formatters.dart` | Formateo de fechas (convertidas desde UTC a la zona horaria de México), sellos de archivo, cantidades y montos. | En cards, Bitácora, Cuadre y exportaciones CSV/PDF. |
| `responsive.dart` | Clases de pantalla (`ScreenClass`) y extensiones `ResponsiveContext` sin librerías externas. | En router, vistas y componentes adaptativos. |
| `timezone_controller.dart` | Catálogo de las 11 zonas horarias IANA de México, persistencia en `SharedPreferences` y conversión UTC $\rightarrow$ zona configurada. | En `injection.dart`, `formatters.dart` y `SettingsTimezoneView`. |

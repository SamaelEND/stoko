# core/utils

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `day_filter.dart` | Filtro inmutable de un solo día calendario (`Todas`, `Hoy`, `Ayer`, fecha exacta) con soporte de zona horaria e intersección con rangos de sesiones. | En `AppDateFilterSection`, `SalesHistoryFilter` y `MovementLogTab`. |
| `formatters.dart` | Formateo de fechas (convertidas desde UTC a la zona horaria de México), sellos de archivo, cantidades y montos. | En cards, Bitácora, Cuadre y exportaciones CSV/PDF. |
| `responsive.dart` | Clases de pantalla (`ScreenClass`) y extensiones `ResponsiveContext` sin librerías externas. | En router, vistas y componentes adaptativos. |
| `text_normalizer.dart` | Normalización de nombres y alias a **Title Case** (`TextNormalizer.toTitleCase`) respetando acentos, guiones y unidades tras dígitos. | En UseCases de Categorías, Productos, Personal y Puntos de Servicio. |
| `timezone_controller.dart` | Catálogo de las 11 zonas horarias IANA de México, persistencia en `SharedPreferences` y conversión UTC $\rightarrow$ zona configurada (incluye `wallClockToUtc` para límites de períodos). | En `injection.dart`, `formatters.dart`, `PeriodFilter` y `SettingsTimezoneView`. |
| `period_filter.dart` | Filtro inmutable por período (`Todas`, `Hoy`, `Semana`, `Mes`, `Año` y rango personalizado) que resuelve sus límites UTC en la zona horaria del punto (semana inicia lunes). | En `AppPeriodFilterSection`, `ExpensesCubit` y consultas de gastos. |
| `uuid_v7.dart` | Generador UUID versión 7 (RFC 9562) 100% offline y monotónico en Dart puro (`UuidV7.generate`, `UuidV7.isValid`). | Como `clientDefault` de todas las claves primarias en `lib/core/database/tables/`. |

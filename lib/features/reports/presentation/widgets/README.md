# `reports/presentation/widgets`

Widgets compartidos entre las 4 secciones de Reportes y subcarpetas por sección (`cuts/`, `sales_history/`, `movement_log/`, `person_consumption/`).

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `report_active_filter_chips.dart` | Constructor compartido de chips activos para `AppListToolbar` en Reportes. | En `cuts/`, `sales_history/`, `movement_log/` y `person_consumption/`. |
| `report_detail_page.dart` | Vista/hoja de detalle reutilizable para registros de reportes. | Compartido entre `cuts/`, `sales_history/` y `movement_log/`. |
| `reports_header_actions.dart` | Acciones de exportación y utilidades en la cabecera de Reportes. | En `ReportsView`. |

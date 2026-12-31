# features/reports/presentation/widgets

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `cut_hub_tab.dart` | Vista unificada de **Corte** con 3 segmentos (`Por producto`, `Por categoría`, `Cortes`), usando `AppDataTableCard` en escritorio y `AppDataListCard` en móvil. | Sección `Corte` en `ReportsView`. |
| `cut_category_section.dart` | Sección **Por categoría** del módulo Corte usando `AppDataTableCard` en escritorio y tarjetas en móvil. | Dentro de `CutHubTab`. |
| `cut_audit_modal.dart` | Modal adaptativo (`showAppBottomSheet` + `AppModalLayout`) para registrar cortes por producto o categoría sin modificar stock, con selector de unidad si hay mixtas, alcance Total/Bodega/Venta y nota obligatoria si hay diferencia. | Desde `CutHubTab` y `CutByCategorySection`. |
| `cuts_export_modal.dart` | Modal adaptativo para elegir qué cortes exportar a CSV o PDF (por producto, por categoría o ambos) + átomos `CutStockSummaryWrap`, `CutSystemMetric` y `CutDifferencePill`. | Desde `ReportsHeaderActions` (segmento `Cortes`) y `CutAuditModal`. |
| `reconciliation_history_section.dart` | Historial unificado de cortes guardados (producto y categoría) con `AppDataTableCard` en escritorio y tarjetas en móvil. | Segmento `Cortes` en `CutHubTab`. |
| `reports_header_actions.dart` | Acciones de exportación (WhatsApp, CSV, PDF) y menús de cabecera de Reportes para móvil y escritorio. | En `ReportsView`. |
| `reconciliation_export_actions.dart` | Exportadores de archivo CSV y PDF offline para Cortes, Bitácora y Consumos. | En `ReportsHeaderActions`. |
| `report_detail_page.dart` | Pantalla completa reutilizable de detalle de solo lectura con botón de retroceso (`ReportDetailPage`). | Al tocar una tarjeta móvil en Bitácora o Cortes. |
| `movement_log_tab.dart` | Bitácora con `AppDataTableCard` en escritorio, tarjetas en móvil y `AdaptiveFilterAnchor` (acordeón exclusivo multi-selección). | Sección `Bitácora` en `ReportsView`. |
| `movement_log_filter_panel.dart` | Panel `AppFilterPanelFrame` con `AppFilterAccordionSection` exclusivo y selección múltiple para Bitácora. | Dentro de `AdaptiveFilterAnchor` en `MovementLogTab`. |
| `movement_log_export_modal.dart` | Modal adaptativo (`showAppBottomSheet` + `AppModalLayout`) con acordeón exclusivo y selección múltiple (todo marcado por defecto) para exportar Bitácora a CSV, PDF o WhatsApp. | Desde `ReportsHeaderActions` al exportar Bitácora. |
| `person_consumption_tab.dart` | Consumo interno agrupado por persona y producto con `AppDataTableCard` en escritorio, tarjetas en móvil y filtro por sesión. | Sección `Consumos` en `ReportsView`. |
| `sales_history_tab.dart` | Historial de ventas y devoluciones en solo lectura con `AppDataTableCard` en escritorio, tarjetas en móvil y filtro por fecha/sesión. | Sección `Historial de ventas` en `ReportsView`. |
| `sales_history_filter_panel.dart` | Panel `AppFilterPanelFrame` con `AppDateFilterSection`, sesiones acotadas al día, estado y categorías para `Reportes › Historial de ventas`. | Dentro de `AdaptiveFilterAnchor` en `SalesHistoryTab`. |
| `sales_history_export_modal.dart` | Modal adaptativo para elegir sesiones y estado (`Solo vigentes` / `Incluir anuladas`) al exportar `Historial de ventas` a CSV o PDF. | Desde `ReportsHeaderActions`. |

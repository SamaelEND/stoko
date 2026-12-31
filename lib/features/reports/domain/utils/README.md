# features/reports/domain/utils

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `report_exporter.dart` | Genera resúmenes para WhatsApp y archivos CSV de Cuadre, Bitácora, Cortes y Consumos. | En `ReportsHeaderActions` y `reconciliation_export_actions.dart`. |
| `report_pdf_exporter.dart` | Genera PDFs offline de Cuadre, Bitácora y Consumos por personal. | En `reconciliation_export_actions.dart`. |
| `cuts_pdf_exporter.dart` | Genera PDF offline dedicado de Cortes con tablas separadas por producto y por categoría. | En `reconciliation_export_actions.dart` al exportar desde el segmento `Cortes`. |
| `movement_log_pdf_exporter.dart` | Genera PDF offline de Bitácora con encabezado de alcance, tablas separadas por sesión y columnas independientes (`Monto / Costo`, `Estado`, `Nota`). | Invocado desde `ReportPdfExporter.buildMovementLogPdf`. |
| `sales_history_filter.dart` | Lógica pura de filtrado y agregación de ventas y devoluciones por fecha, sesión, categoría, estado y búsqueda. | En `SalesHistoryTab` y `ReportsView`. |
| `sales_history_pdf_exporter.dart` | Genera PDF offline de Historial de ventas con encabezado de sesiones incluidas y tablas separadas por sesión con subtotales. | En `reconciliation_export_actions.dart` al exportar `Reportes › Historial de ventas`. |

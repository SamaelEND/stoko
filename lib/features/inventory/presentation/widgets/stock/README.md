# `inventory/presentation/widgets/stock`

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `allocate_variant_stock_dialog.dart` | Diálogo para asignar stock existente a variantes del producto. | Desde `inventory_sheet_actions.dart`. |
| `inventory_detail_sheet.dart` | Hoja/panel de detalle de existencias y movimientos de un producto. | Desde `InventoryDashboardView`. |
| `inventory_filter_anchor.dart` | Panel de filtros adaptativo (`En punto` / `Con stock` / `Catálogo` y categoría). | En `InventoryDashboardView`. |
| `inventory_product_card.dart` | Tarjeta operativa por producto mostrando Bodega, Venta y acciones en móvil. | En `InventoryDashboardView` (móvil). |
| `inventory_sheet_actions.dart` | Helpers para abrir hojas y diálogos de movimientos de inventario. | Desde `InventoryDashboardView`. |
| `inventory_stock_table.dart` | Tabla de existencias sobre `AppDataTableCard` para escritorio/tablet. | En `InventoryDashboardView` (escritorio/tablet). |
| `inventory_variant_sections.dart` | Secciones visuales de desglose y selección de variantes en existencias. | En `InventoryDetailSheet` y `MovementBottomSheet`. |
| `movement_bottom_sheet.dart` | Hoja modal para Compra, Surtir, Devolver, Venta, Uso interno, Merma y Ajuste. | Desde `inventory_sheet_actions.dart`. |

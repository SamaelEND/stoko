# features/inventory/presentation/widgets

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `inventory_filter_anchor.dart` | Panel de filtros adaptativo para el Dashboard de Inventario (`En punto` / `Con stock` / `Catálogo` y categoría) con recálculo en vivo. | En la barra de herramientas de `InventoryDashboardView`. |
| `inventory_product_card.dart` | Tarjeta operativa por producto mostrando Bodega, Venta, empaques y acciones en móvil. | Dentro de `CardGrid` en `InventoryDashboardView` (móvil). |
| `inventory_stock_table.dart` | `InventoryStockTable` sobre `AppDataTableCard` con Bodega/Venta + equivalente en empaques e iconos con tooltip para Comprar, Surtir y más movimientos. | En `InventoryDashboardView` (escritorio/tablet). |
| `movement_bottom_sheet.dart` | Hoja inferior rápida para Compra (con costo opcional), Surtir, Devolver, Venta, Uso interno, Merma y Ajuste. | Desde `InventoryDashboardView`. |
| `physical_count_sheet.dart` | Hoja inferior de Conteo Físico con cálculo de diferencia en vivo y opción de Merma/Ajuste. | Desde el menú de producto en `InventoryDashboardView`. |
| `quick_sale_sheet.dart` | Modal adaptativo para registrar ventas, uso interno, compras o surtido rápido con selector buscable. | Desde `SalesView` e `InventoryDashboardView`. |
| `sale_row_card.dart` | Tarjeta de venta registrada, placeholder oculto, filtro `SalesFilterAnchor` y acciones de cabecera. | En `SalesView`. |
| `sales_list_section.dart` | Sección desplazable del cuerpo de Ventas (estados vacíos y lista de tarjetas a ancho completo). | En `SalesView`. |
| `void_sale_dialog.dart` | Diálogo estándar (`AppDialog`) para anular total o parcialmente una venta con chips rápidos y motivo. | Desde el botón anular de `SaleRowCard` en `SalesView`. |
| `work_session_controls.dart` | Chip `WorkSessionStatusChip` y texto de sesión activa para `AppPageHeader`, modal adaptativo (`showAppBottomSheet` + `AppModalLayout`) para iniciar sesión y confirmación de cierre (`showAppConfirmDialog`). | Exclusivamente en `SalesView`. |

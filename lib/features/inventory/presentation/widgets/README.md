# features/inventory/presentation/widgets

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `inventory_filter_anchor.dart` | Panel de filtros adaptativo para el Dashboard de Inventario (`En punto` / `Con stock` / `Catálogo` y categoría) con recálculo en vivo. | En la barra de herramientas de `InventoryDashboardView`. |
| `inventory_product_card.dart` | Tarjeta operativa por producto mostrando Bodega, Venta, empaques y acciones en móvil. | Dentro de `CardGrid` en `InventoryDashboardView` (móvil). |
| `inventory_stock_table.dart` | `InventoryStockTable` sobre `AppDataTableCard` con Bodega/Venta + equivalente en empaques e iconos con tooltip para Comprar, Surtir y más movimientos. | En `InventoryDashboardView` (escritorio/tablet). |
| `movement_bottom_sheet.dart` | Hoja inferior rápida para Compra (con costo opcional), Surtir, Devolver, Venta, Uso interno (`Operación / Personal`), Merma y Ajuste. | Desde `InventoryDashboardView`. |
| `quick_sale_person_section.dart` | Secciones de apoyo de `QuickSaleSheet`: selector `Operación / Personal` con búsqueda por nombre/alias y atajo a crear personal, más selector de destino de devolución. | Dentro de `quick_sale_sheet.dart`. |
| `quick_sale_sheet.dart` | Modal adaptativo para registrar ventas (cantidad 1 y monto autocalculado), devoluciones de cliente, uso interno, compras o surtido rápido. | Desde `SalesView` e `InventoryDashboardView`. |
| `sale_row_card.dart` | Tarjeta de venta registrada, placeholder oculto, filtro `SalesFilterAnchor` y acciones de cabecera. | En `SalesView`. |
| `sales_list_section.dart` | Sección desplazable del cuerpo de Ventas (estados vacíos y lista de tarjetas a ancho completo). | En `SalesView`. |
| `work_session_controls.dart` | Chip `WorkSessionStatusChip` y texto de sesión/turno activo para `AppPageHeader`, modal adaptativo (`showAppBottomSheet` + `AppModalLayout`) para iniciar sesión (con responsable del primer turno) y confirmación de cierre (`showAppConfirmDialog`). | Exclusivamente en `SalesView`. |
| `work_shift_modal.dart` | Modal adaptativo (`runSwitchWorkShiftFlow`) para registrar un relevo de turno dentro de la sesión abierta. | Exclusivamente en `SalesView`. |

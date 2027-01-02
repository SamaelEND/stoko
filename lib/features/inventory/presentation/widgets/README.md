# features/inventory/presentation/widgets

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `inventory_filter_anchor.dart` | Panel de filtros adaptativo para el Dashboard de Inventario (`En punto` / `Con stock` / `Catálogo` y categoría) con recálculo en vivo. | En la barra de herramientas de `InventoryDashboardView`. |
| `inventory_product_card.dart` | Tarjeta operativa por producto mostrando Bodega, Venta, empaques y acciones en móvil. | Dentro de `CardGrid` en `InventoryDashboardView` (móvil). |
| `inventory_stock_table.dart` | `InventoryStockTable` sobre `AppDataTableCard` con Bodega/Venta + equivalente en empaques e iconos con tooltip para Comprar, Surtir y más movimientos. | En `InventoryDashboardView` (escritorio/tablet). |
| `movement_bottom_sheet.dart` | Hoja inferior rápida para Compra (con costo opcional), Surtir, Devolver, Venta, Uso interno (`Operación / Personal`), Merma y Ajuste. | Desde `InventoryDashboardView`. |
| `quick_sale_person_section.dart` | Secciones de apoyo de `QuickSaleSheet`: selector `Operación / Personal` con búsqueda por nombre/alias y atajo a crear personal, más selector de destino de devolución. | Dentro de `quick_sale_sheet.dart`. |
| `quick_sale_sheet.dart` | Modal adaptativo para devoluciones de cliente, uso interno, compras o surtido rápido. | Desde `SalesView` (devoluciones y uso interno) e `InventoryDashboardView`. |
| `sale_add_to_cart_controls.dart` | Controles reutilizables del modal de Ventas: `SaleQuantityControlRow` (stepper `- [ 1 ] +`), `SaleSelectionSummaryCard` y `SaleProductCartChips`. | Dentro de `sale_add_to_cart_dialog.dart` y `sale_add_to_cart_layouts.dart`. |
| `sale_add_to_cart_dialog.dart` | Orquestador `showSaleAddToCartDialog` con estado de selección, validaciones y avisos de respaldo Bodega/General. | Desde `SalesView` al pulsar `Agregar al carrito` en una tarjeta. |
| `sale_add_to_cart_layouts.dart` | Layouts adaptativos del selector de venta: `SaleDesktopTwoColumnDialog` (2 columnas) y `SaleMobileAddToCartSheet` (bottom sheet con footer fijo). | Invocados por `sale_add_to_cart_dialog.dart`. |
| `sale_add_to_cart_parts.dart` | Cabecera `SaleProductInfoHeader`, carrusel horizontal `SaleVariantCarousel` y caja `SaleOptionalAttributesBox`. | Dentro de `sale_add_to_cart_dialog.dart` y `sale_add_to_cart_layouts.dart`. |
| `sale_cart_customer_field.dart` | Selector opcional de cliente buscable por nombre o alias para la venta en curso. | En `SaleCartPanel` y `SaleCartSheet`. |
| `sale_cart_line_list.dart` | Lista de tarjetas individuales del carrito separadas por un espacio uniforme. | En `SaleCartPanel` y `SaleCartSheet`. |
| `sale_cart_line_tile.dart` | Tarjeta individual de dos filas: inicial, nombre, precio y eliminar arriba; subtotal a la izquierda y chip de cantidad a la derecha abajo. | Dentro de `SaleCartLineList`. |
| `sale_cart_panel.dart` | Panel lateral derecho del carrito para tablet/escritorio con total, cliente y acciones. | En `SalesView` cuando hay productos en el carrito y `!isCompact`. |
| `sale_cart_sheet.dart` | Bottom sheet móvil con el desglose editable del carrito, `Vaciar` en la cabecera, total y `Registrar venta`/`Iniciar sesión`. | Desde la barra de resumen de `SalesView`. |
| `sale_cart_summary_bar.dart` | Barra fija inferior móvil con número de productos, total y acceso al carrito. | En `SalesView` cuando hay productos en el carrito y `isCompact`. |
| `sales_catalog_filter.dart` | Funciones puras para filtrar productos activos con stock en Venta y contar por categoría. | En `SalesView` y `SalesFilterAnchor`. |
| `sales_catalog_pane.dart` | Cuerpo del catálogo vendible con encabezado desplazable, estados vacíos y `SalesNoActivePointScaffold`. | En `SalesView`. |
| `sales_checkout_flow.dart` | Muestra el resumen de la venta con `showAppConfirmDialog` y ejecuta el registro confirmado. | En `SalesView` al registrar una venta. |
| `sales_filter_anchor.dart` | Panel de filtros adaptativo por categoría sobre el catálogo vendible. | En la barra de herramientas de `SalesView`. |
| `sales_header_actions.dart` | Acciones de cabecera de Ventas: `Historial de ventas`, devoluciones, uso interno y control de sesión. | En `SalesView` (escritorio y menú móvil). |
| `sales_product_card.dart` | Tarjeta de producto vendible: imagen placeholder con badge numérico de cantidad en carrito, nombre, precio, stock en Venta, cantidad y `Agregar al carrito`. | Dentro de `SalesProductGrid`. |
| `sales_product_grid.dart` | Cuadrícula adaptable de tarjetas con encabezado opcional y altura flexible por fila. | En `SalesCatalogPane`. |
| `sales_quick_operations.dart` | Ejecuta `showQuickSaleSheet` para Devolución de cliente o Uso interno y notifica el resultado. | Desde `SalesView`. |
| `sales_session_flows.dart` | Construye los flujos de iniciar, relevar y cerrar sesión/turno; al cerrar sesión vacía el carrito. | En `SalesView`. |
| `work_session_controls.dart` | Chip `WorkSessionStatusChip` y texto de sesión/turno activo para `AppPageHeader`, modal adaptativo (`showAppBottomSheet` + `AppModalLayout`) para iniciar sesión (con responsable del primer turno) y confirmación de cierre (`showAppConfirmDialog`). | Exclusivamente en `SalesView`. |
| `work_shift_modal.dart` | Modal adaptativo (`runSwitchWorkShiftFlow`) para registrar un relevo de turno dentro de la sesión abierta. | Exclusivamente en `SalesView`. |

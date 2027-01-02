# `sales/presentation/widgets/cart`

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `sale_add_to_cart_controls.dart` | Controles de cantidad, variante, presentación y precio al agregar al carrito. | En `SaleAddToCartDialog` y `sale_add_to_cart_layouts.dart`. |
| `sale_add_to_cart_dialog.dart` | Modal adaptativo para agregar o editar una línea del carrito. | Desde `sales_checkout_flow.dart`. |
| `sale_add_to_cart_layouts.dart` | Layouts compacto y amplio del modal de agregar al carrito. | En `SaleAddToCartDialog`. |
| `sale_add_to_cart_parts.dart` | Sub-componentes visuales del modal de agregar al carrito. | En `SaleAddToCartDialog`. |
| `sale_cart_customer_field.dart` | Selector de cliente para la venta (por defecto Cliente general). | En `SaleCartPanel` y `SaleCartSheet`. |
| `sale_cart_line_list.dart` | Lista de líneas agregadas al carrito con acciones de edición y borrado. | En `SaleCartPanel` y `SaleCartSheet`. |
| `sale_cart_line_tile.dart` | Fila individual de línea de carrito. | Dentro de `SaleCartLineList`. |
| `sale_cart_panel.dart` | Panel lateral fijo del carrito para escritorio/tablet. | En `SalesView` (escritorio/tablet). |
| `sale_cart_sheet.dart` | Hoja modal del carrito para móvil. | En `SalesView` (móvil). |
| `sale_cart_summary_bar.dart` | Barra inferior flotante de resumen del carrito en móvil. | En `SalesView` (móvil). |
| `sales_checkout_flow.dart` | Flujo de apertura del modal de agregar y confirmación de cobro. | En `SalesView` y `SaleAddToCartDialog`. |

# `inventory/presentation/widgets/products`

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `product_actions.dart` | Helpers para abrir formularios, precios, presentaciones y variantes de producto. | En `ProductsView`. |
| `product_detail_sheet.dart` | Hoja/panel de detalle de un producto del catálogo. | Desde `ProductsView`. |
| `product_form_dialog.dart` | Diálogo para crear o editar un producto. | Desde `ProductsView` y `product_actions.dart`. |
| `product_packages_sheet.dart` | Hoja para configurar presentaciones/empaques de un producto. | Desde `product_actions.dart`. |
| `product_sale_price_dialog.dart` | Diálogo independiente para editar el precio de venta por unidad base. | Desde `product_actions.dart`. |
| `product_variants_sheet.dart` | Hoja para gestionar variantes asignadas a un producto. | Desde `product_actions.dart`. |
| `products_filter_anchor.dart` | Panel de filtros adaptativo de Productos (visibilidad y categorías). | En `ProductsView`. |
| `products_table.dart` | Tabla de productos sobre `AppDataTableCard` para escritorio/tablet. | En `ProductsView` (escritorio/tablet). |

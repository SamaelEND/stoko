# features/catalogs/presentation/widgets

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalog_cards.dart` | Tarjetas compactas `ProductCard`, `PersonCard`, `CatalogStatusBadge` y `CatalogMetaChip` reutilizables en tarjetas y tablas. | En las vistas de `catalogs`. |
| `category_widgets.dart` | Tarjeta compacta `CategoryCard` con código, conteo y descripción opcional. | En `CategoriesView` y pruebas. |
| `package_widgets.dart` | `PackageCard` y `PackagesDataTable` para el catálogo global de presentaciones con descripción y conteo de productos. | En `PackagesView`. |
| `products_table.dart` | `ProductsDataTable` sobre `AppDataTableCard` (máx. 2 empaques + `+N`, fila clicable a detalle y acciones de editar, precio, presentaciones y estado). | En `ProductsView` en escritorio/tablet. |
| `product_detail_sheet.dart` | `showProductDetailSheet` sobre `showAppDetailSheet` (panel lateral en escritorio, pantalla completa en móvil) con secciones y acciones independientes de precio y presentaciones. | Desde `ProductsView` al presionar una fila o tarjeta. |
| `product_actions.dart` | Funciones `openProductSalePriceAction` y `openProductPackagesAction` que abren las acciones de producto, llaman al Cubit y notifican el resultado. | Desde `ProductsView` y el detalle de producto. |
| `product_sale_price_dialog.dart` | Acción adaptativa (bottom sheet en móvil, diálogo en escritorio) para editar o quitar el precio de venta por unidad base. | Desde `openProductSalePriceAction`. |
| `product_packages_sheet.dart` | Acción adaptativa para asignar presentaciones del catálogo al producto capturando solo la cantidad que trae cada una. | Desde `openProductPackagesAction`. |
| `category_form_dialog.dart` | Formulario adaptativo para crear y editar categorías (nombre, descripción opcional, código y estado). | Desde `CategoriesView`. |
| `package_form_dialog.dart` | Formulario adaptativo para crear y editar presentaciones (nombre, descripción opcional y estado). | Desde `PackagesView`. |
| `product_form_dialog.dart` | Formulario adaptativo para crear y editar la identidad del producto (categoría preseleccionable, unidad base, decimales y estado). | Desde `ProductsView`. |
| `person_form_dialog.dart` | Formulario adaptativo para alta rápida y edición de personal. | Desde `PeopleView`. |

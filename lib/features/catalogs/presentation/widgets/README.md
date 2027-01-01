# features/catalogs/presentation/widgets

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalog_cards.dart` | Tarjetas compactas `ProductCard`, `CategoryCard`, `PersonCard` y `CatalogStatusBadge` reutilizable en tarjetas y tablas. | En las vistas de `catalogs`. |
| `products_table.dart` | `ProductsDataTable` sobre `AppDataTableCard` (máx. 2 empaques + `+N`, fila clicable a detalle y acciones rápidas). | En `ProductsView` en escritorio/tablet. |
| `product_detail_sheet.dart` | `showProductDetailSheet` sobre `showAppDetailSheet` (panel lateral en escritorio, pantalla completa en móvil) con edición y estado. | Desde `ProductsView` al presionar una fila o tarjeta. |
| `category_form_dialog.dart` | Formulario adaptativo para crear y editar categorías. | Desde `CategoriesView`. |
| `product_form_dialog.dart` | Formulario adaptativo para crear y editar productos (categoría preseleccionable, unidad base, precio de venta opcional, decimales y empaques). | Desde `ProductsView`. |
| `product_package_draft_card.dart` | Tarjeta de captura de una presentación/empaque (`ProductPackageDraft` + `ProductPackageDraftCard`). | Dentro de `product_form_dialog.dart`. |
| `person_form_dialog.dart` | Formulario adaptativo para alta rápida y edición de personal. | Desde `PeopleView`. |

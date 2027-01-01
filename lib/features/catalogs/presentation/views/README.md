# features/catalogs/presentation/views

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `products_view.dart` | Listado (`AppDataTableCard` en escritorio/tablet y `ProductCard` en móvil), búsqueda, `AdaptiveFilterAnchor` por categoría y alta/edición de identidad de productos; abre las acciones independientes de precio de venta y presentaciones. | Pestaña Productos en `InventoryHubView`. |
| `packages_view.dart` | Listado (`AppDataTableCard` en escritorio/tablet y `PackageCard` en móvil), búsqueda por nombre/descripción, filtro de activas y gestión del catálogo global de presentaciones. | Pestaña Presentaciones en `InventoryHubView`. |
| `categories_view.dart` | Listado (`AppDataTableCard` en escritorio/tablet y `CategoryCard` en móvil), búsqueda por nombre/código/descripción y gestión de categorías. | Pestaña Categorías en `InventoryHubView`. |
| `people_view.dart` | Listado (`AppDataTableCard` en escritorio/tablet y `PersonCard` en móvil), búsqueda por nombre/alias, confirmación al activar/desactivar y alta rápida de personal. | Ruta `/people` en `app_router.dart`. |

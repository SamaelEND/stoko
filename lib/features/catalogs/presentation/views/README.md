# features/catalogs/presentation/views

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `products_view.dart` | Listado (`AppDataTableCard` en escritorio/tablet y `ProductCard` en móvil), búsqueda, `AdaptiveFilterAnchor` por categoría y gestión de productos. | Pestaña Productos en `InventoryHubView`. |
| `categories_view.dart` | Listado (`AppDataTableCard` en escritorio/tablet y `CategoryCard` en móvil), búsqueda por nombre/código y gestión de categorías. | Pestaña Categorías en `InventoryHubView`. |
| `people_view.dart` | Listado (`AppDataTableCard` en escritorio/tablet y `PersonCard` en móvil), búsqueda por nombre/alias, confirmación al activar/desactivar y alta rápida de personal. | Ruta `/people` en `app_router.dart`. |

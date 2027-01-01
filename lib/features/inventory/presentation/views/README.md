# features/inventory/presentation/views

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `inventory_hub_view.dart` | Contenedor de sub-secciones de Inventario (Existencias, Productos, Presentaciones y Categorías) con sidebar en escritorio y `NavigationBar` en móvil. | Rama `/inventory` en `app_router.dart`. |
| `inventory_dashboard_view.dart` | Dashboard del punto activo con buscador, `InventoryFilterAnchor`, `InventoryStockTable` en escritorio y `InventoryProductCard` en móvil (muestra insumos con compra/movimiento en el punto). | Pestaña Existencias en `InventoryHubView`. |
| `sales_view.dart` | Punto de venta del turno activo: catálogo de tarjetas con stock en Venta, carrito en `SaleCartCubit`, panel lateral en escritorio/tablet, barra + bottom sheet en móvil y registro confirmado. | Rama `/sales` en `app_router.dart`. |

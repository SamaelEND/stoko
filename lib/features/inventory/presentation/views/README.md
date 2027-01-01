# features/inventory/presentation/views

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `inventory_dashboard_view.dart` | Dashboard del punto activo con buscador, `InventoryFilterAnchor`, `InventoryStockTable` en escritorio y `InventoryProductCard` en móvil (muestra insumos con compra/movimiento en el punto). | Rama principal `/inventory` en `app_router.dart`. |
| `sales_view.dart` | Punto de venta del turno activo: catálogo de tarjetas con stock en Venta, carrito en `SaleCartCubit`, panel lateral en escritorio/tablet, barra + bottom sheet en móvil y registro confirmado. | Rama `/sales` en `app_router.dart`. |

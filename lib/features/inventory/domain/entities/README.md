# features/inventory/domain/entities

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `stock_zone.dart` | Enum `StockZone` (`warehouse`, `sales`). | En movimientos, conteo físico y DAOs. |
| `movement_type.dart` | Enum `MovementType` con los 8 tipos de movimiento y mapeo SQL. | En `Movement`, `MovementsDao`, UseCases y UI operativa. |
| `point_stock.dart` | Entidad `PointStock` con saldos de Bodega y Venta. | En validaciones de stock y repositorio de inventario. |
| `movement.dart` | Entidad inmutable `Movement` de la bitácora de inventario. | En operaciones diarias, anulaciones y reportes. |
| `inventory_item.dart` | Vista de dominio que une producto, categoría y saldos + equivalente exacto en empaques. | En el Dashboard del punto activo y catálogo de Ventas. |
| `sale_cart_line.dart` | Línea de venta en curso con producto, cantidad, precio unitario, stock disponible y subtotal exacto. | En `SaleCartState` y widgets del carrito. |

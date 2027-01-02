# `inventory/domain/entities`

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `category.dart` | Entidad de categoría de producto. | En catálogos, filtros e inventario. |
| `inventory_item.dart` | Agregado de producto con existencias Bodega/Venta y variantes en un punto. | En `InventoryCubit`, Existencias y Ventas. |
| `movement.dart` | Entidad de movimiento de inventario. | En `InventoryCubit` y Reportes. |
| `movement_type.dart` | Enum `MovementType` con tipos de movimiento de stock. | En movimientos, inventario y bitácora. |
| `package.dart` | Entidad de presentación (Caja, Paquete, Docena, etc.). | En Presentaciones y Productos. |
| `point_stock.dart` | Entidad de saldo de un producto en un punto de servicio. | En `InventoryRepository`. |
| `product.dart` | Entidad de producto del catálogo global. | En Productos, Existencias, Ventas y Reportes. |
| `product_package.dart` | Relación producto-presentación con equivalencia en unidades base. | En Productos, Existencias y Ventas. |
| `product_variant.dart` | Entidad de variante concreta de un producto. | En Productos, Existencias y Ventas. |
| `stock_zone.dart` | Enum `StockZone` (`warehouse` / `sales`). | En movimientos y cortes. |
| `variant_attribute.dart` | Entidad de atributo de variante (ej. Talla, Color) y sus valores. | En Variantes y Productos. |

# features/inventory/domain/usecases

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `inventory_usecases.dart` | Casos de uso de inventario, registro de movimientos con conversión de empaques, venta multi-línea atómica (`RegisterSaleUseCase`), conteo físico y validaciones de stock. | En `InventoryCubit`, Ventas y `core/di/injection.dart`. |

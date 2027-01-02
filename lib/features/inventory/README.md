# `inventory`

Módulo de Inventario: Existencias (Bodega/Venta y movimientos), Productos, Presentaciones, Variantes y Categorías.

| Carpeta | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `data/` | Mappers y repositorios de inventario, catálogos y variantes sobre Drift DAOs. | Registrados en `injection.dart`. |
| `domain/` | Entidades, contratos de repositorio, casos de uso y generadores de código/SKU. | Consumidos por `InventoryCubit`, `CatalogsCubit` y otros módulos. |
| `presentation/` | Cubits (`InventoryCubit`, `CatalogsCubit`), vistas del hub y widgets separados por sub-módulo (`stock/`, `products/`, `packages/`, `variants/`, `categories/`). | En la ruta `/inventory` y sus sub-secciones. |

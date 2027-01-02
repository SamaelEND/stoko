# `sales`

Módulo de Ventas del turno activo: catálogo vendible, carrito, cobro, operaciones rápidas y control de sesiones/turnos.

| Carpeta | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `domain/` | Entidad `SaleCartLine` del carrito de venta. | En `SaleCartCubit` y widgets de carrito. |
| `presentation/` | Cubit del carrito, `SalesView` y widgets agrupados por sub-módulo (`catalog/`, `cart/`, `quick_operations/`, `sessions/`). | En la ruta principal `/sales`. |

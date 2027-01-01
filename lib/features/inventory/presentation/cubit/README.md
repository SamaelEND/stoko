# features/inventory/presentation/cubit

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `inventory_state.dart` | Estado inmutable `InventoryState` con existencias por producto y movimientos recientes. | En `InventoryCubit` y `InventoryDashboardView`. |
| `inventory_cubit.dart` | Orquesta carga de saldos, registro de movimientos, venta multi-artículo atómica (`registerSale`), conteo físico y recarga. | Provisto en `app_router.dart` y consumido en el Dashboard y Ventas. |
| `sale_cart_state.dart` | Estado inmutable de la venta en curso: líneas, cliente opcional, total exacto y validación de stock. | En `SaleCartCubit` y widgets del carrito. |
| `sale_cart_cubit.dart` | Carrito en memoria ligado al punto activo: agrega/fusiona cantidades, incrementa, elimina, selecciona cliente y sincroniza stock. | Provisto en el shell (`app_router.dart`) y consumido en `SalesView`. |

# features/inventory/presentation/cubit

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `inventory_state.dart` | Estado inmutable `InventoryState` con existencias por producto y movimientos recientes. | En `InventoryCubit` y `InventoryDashboardView`. |
| `inventory_cubit.dart` | Orquesta carga de saldos, registro de movimientos, conteo físico y anulaciones. | Provisto en `app_router.dart` y consumido en el Dashboard. |

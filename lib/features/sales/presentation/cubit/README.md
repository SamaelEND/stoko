# `sales/presentation/cubit`

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `sale_cart_cubit.dart` | Gestiona líneas del carrito, cliente seleccionado y validación previa al cobro. | Provisto en `app_router.dart` y consumido en `SalesView`. |
| `sale_cart_state.dart` | Estado inmutable del carrito de ventas (`SaleCartState`). | Emitido por `SaleCartCubit`. |

# features/expenses/presentation/cubit

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `expenses_state.dart` | Estado inmutable con período (default mes actual), filtros, lista, resumen, categorías, sesiones/turnos y `toFilterParams` que resuelve el rango UTC del período. | En `ExpensesCubit`, vistas y widgets del módulo Gastos. |
| `expenses_cubit.dart` | Cubit del módulo: carga por punto, filtros multi-selección (período, categorías, personas, sesiones, búsqueda), CRUD de gastos y categorías con recarga de lista + resumen. | Proveído en el shell (`app_router.dart`) y en `injection.dart`. |

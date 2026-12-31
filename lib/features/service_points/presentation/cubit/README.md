# features/service_points/presentation/cubit

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `service_points_state.dart` | Estado inmutable `ServicePointsState` con listado, punto activo y estado de carga/envío. | En `ServicePointsCubit` y `ServicePointsView`. |
| `service_points_cubit.dart` | Orquesta carga, cambio de punto activo, candidatos de arrastre, creación con continuidad y cierre. | Provisto en `app_router.dart` y consumido en `ServicePointsView`. |

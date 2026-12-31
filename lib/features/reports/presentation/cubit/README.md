# features/reports/presentation/cubit

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `reports_state.dart` | Estado inmutable `ReportsState` con Cuadrante de Cuadre, Bitácora y Consumo por Personal. | En `ReportsCubit` y `ReportsView`. |
| `reports_cubit.dart` | Orquesta la carga paralela de los 3 reportes para el punto activo. | Provisto en `app_router.dart` y consumido en `ReportsView`. |

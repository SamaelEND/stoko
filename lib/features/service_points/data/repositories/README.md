# features/service_points/data/repositories

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `service_points_repository_impl.dart` | Implementa `ServicePointsRepository` combinando `ServicePointsDao`, `CatalogsDao` y `SharedPreferences`. | Registrado en `core/di/injection.dart`. |

# features/catalogs/data/repositories

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalogs_repository_impl.dart` | Implementa `CatalogsRepository` usando `CatalogsDao`, persiste la última categoría seleccionada de productos en `SharedPreferences` y traduce errores SQLite a `Failure`. | Registrado en `core/di/injection.dart` e inyectado en los casos de uso. |

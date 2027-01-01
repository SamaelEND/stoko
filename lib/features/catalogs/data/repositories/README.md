# features/catalogs/data/repositories

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalogs_repository_impl.dart` | Implementa `CatalogsRepository` usando `CatalogsDao`: categorías, productos, personal, precio de venta independiente, asignaciones de presentaciones y persistencia de la última categoría seleccionada en `SharedPreferences`. | Registrado en `core/di/injection.dart` e inyectado en los casos de uso. |
| `catalogs_repository_packages_mixin.dart` | Mixin (part) con el CRUD y validación de unicidad del catálogo global de presentaciones. | Mezclado dentro de `CatalogsRepositoryImpl`. |

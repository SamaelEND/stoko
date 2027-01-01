# core/di

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `injection.dart` | Configura `get_it` (`getIt`) registrando `AppDatabase`, DAOs, repositorios, casos de uso y Cubits; delega el módulo de catálogos a `catalog_dependencies.dart`. | Al iniciar la app (`main.dart`) y en pruebas que resuelvan dependencias. |
| `catalog_dependencies.dart` | Registra repositorio, casos de uso y `CatalogsCubit` del módulo de catálogos (categorías, presentaciones, productos y personal). | Invocado desde `configureDependencies` en `injection.dart`. |

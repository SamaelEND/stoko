# `inventory/data/repositories`

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalogs_repository_impl.dart` | Implementación de `CatalogsRepository` sobre `CatalogsDao`. | Registrado en `injection.dart`. |
| `catalogs_repository_packages_mixin.dart` | Mixin con operaciones de presentaciones y empaques por producto. | Usado por `CatalogsRepositoryImpl`. |
| `inventory_repository_impl.dart` | Implementación de `InventoryRepository` sobre `MovementsDao`. | Registrado en `injection.dart`. |
| `variants_repository_impl.dart` | Implementación de `VariantsRepository` sobre `CatalogsDao`. | Registrado en `injection.dart`. |

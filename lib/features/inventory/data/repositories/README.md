# features/inventory/data/repositories

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `inventory_repository_impl.dart` | Implementa `InventoryRepository` combinando `MovementsDao`, `ServicePointsDao` y `CatalogsDao`. | Registrado en `core/di/injection.dart`. |

# `inventory/domain/repositories`

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalogs_repository.dart` | Contrato abstracto para categorías, productos, presentaciones y personal. | En casos de uso de inventario y personal. |
| `inventory_repository.dart` | Contrato abstracto para existencias y movimientos de inventario. | En `inventory_usecases.dart`. |
| `variants_repository.dart` | Contrato abstracto para atributos y variantes de producto. | En `variant_usecases.dart`. |

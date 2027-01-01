# features/inventory/domain/repositories

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `inventory_repository.dart` | Contrato abstracto y objetos de solicitud para movimientos, venta multi-línea (`RegisterSaleRequest`/`RecordSaleParams`), stock y conteo físico. | En los casos de uso de `inventory` y `InventoryRepositoryImpl`. |

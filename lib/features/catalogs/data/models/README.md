# features/catalogs/data/models

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalog_mappers.dart` | Convierte entre filas Drift (`*Data`), `*DaoParams` y entidades puras de categorías, presentaciones, productos (resolviendo nombres de presentaciones por join en memoria), personal y precio de venta. | En `CatalogsRepositoryImpl`. |

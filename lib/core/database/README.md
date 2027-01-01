# core/database

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `app_database.dart` | Define `AppDatabase` (Drift), `schemaVersion => 2`, `PRAGMA foreign_keys = ON`, siembras iniciales de categorías, categorías de gasto y presentaciones, y `checkpointWal()`. | En `core/di/injection.dart`, tests en memoria y respaldo SQLite. |
| `tables/` | Definiciones de tablas Drift de Stoko. | Referenciadas por `AppDatabase` y los DAOs. |
| `daos/` | DAOs tipados con `*DaoParams` inmutables y transacciones atómicas. | Registrados en `get_it` y consumidos por repositorios. |
| `converters/` | Mappers exactos entre Value Objects (`Decimal`) y enteros SQLite. | En repositorios y mappers de la capa `data/`. |

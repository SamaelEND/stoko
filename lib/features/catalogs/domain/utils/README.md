# features/catalogs/domain/utils

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `category_code_generator.dart` | Normaliza códigos a mayúsculas y genera el siguiente código incremental `<PREFIJO>-NNN`. | En `CatalogsRepositoryImpl`, `CategoryUseCases` y migración `v1 → v2` de `AppDatabase`. |

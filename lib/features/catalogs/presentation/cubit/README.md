# features/catalogs/presentation/cubit

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalogs_state.dart` | Estado inmutable `CatalogsState` para categorías, productos y personal. | En `CatalogsCubit` y vistas de `catalogs`. |
| `catalogs_cubit.dart` | Orquesta carga, alta, edición, activación/desactivación y recuerda la última categoría elegida al crear productos. | Provisto en `CatalogsPage` y consumido en las 3 vistas de catálogos. |

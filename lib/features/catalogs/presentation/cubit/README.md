# features/catalogs/presentation/cubit

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalogs_state.dart` | Estado inmutable `CatalogsState` para categorías, productos y personal. | En `CatalogsCubit` y vistas de `catalogs`. |
| `catalogs_cubit.dart` | Orquesta carga, alta, edición y activación/desactivación mediante casos de uso. | Provisto en `CatalogsPage` y consumido en las 3 vistas de catálogos. |

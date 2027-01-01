# features/catalogs/presentation/cubit

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalogs_state.dart` | Estado inmutable `CatalogsState` para categorías, presentaciones, productos y personal. | En `CatalogsCubit` y vistas de `catalogs`. |
| `catalogs_cubit.dart` | Orquesta carga, alta, edición, activación/desactivación de categorías, presentaciones, productos y personal; además del precio de venta y presentaciones asignadas por producto. | Provisto en `app_router.dart` y consumido en las 4 vistas de catálogos. |

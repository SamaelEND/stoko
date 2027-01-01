# features/catalogs/domain/usecases

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `category_usecases.dart` | Casos de uso de lectura, alta y actualización de categorías. | En `CatalogsCubit` y DI (`core/di/injection.dart`). |
| `product_usecases.dart` | Casos de uso de lectura, alta y actualización de productos con validación de empaque y decimales, más lectura/escritura de la última categoría seleccionada. | En `CatalogsCubit` y DI (`core/di/injection.dart`). |
| `person_usecases.dart` | Casos de uso de lectura, alta rápida y actualización de personal. | En `CatalogsCubit` y DI (`core/di/injection.dart`). |

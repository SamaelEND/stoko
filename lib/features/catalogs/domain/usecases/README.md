# features/catalogs/domain/usecases

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `category_usecases.dart` | Casos de uso de lectura, alta y actualización de categorías con validación y descripción opcional. | En `CatalogsCubit` y DI (`core/di/injection.dart`). |
| `package_usecases.dart` | Casos de uso de lectura, alta y actualización de presentaciones del catálogo global con validación de nombre y descripción. | En `CatalogsCubit` y DI (`core/di/injection.dart`). |
| `product_usecases.dart` | Casos de uso de identidad de productos, `UpdateProductSalePriceUseCase` para precio por unidad base y `UpdateProductPackagesUseCase` para asignaciones únicas con cantidad válida; más lectura/escritura de la última categoría seleccionada. | En `CatalogsCubit` y DI (`core/di/injection.dart`). |
| `person_usecases.dart` | Casos de uso de lectura, alta rápida y actualización de personal. | En `CatalogsCubit` y DI (`core/di/injection.dart`). |

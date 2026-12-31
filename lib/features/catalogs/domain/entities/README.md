# features/catalogs/domain/entities

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `category.dart` | Entidad inmutable `Category` del catálogo global. | En dominio, repositorios y UI de catálogos, filtros e inventario. |
| `product.dart` | Entidad inmutable `Product` con unidad base, decimales y lista de presentaciones. | En catálogos, puntos de servicio, movimientos y reportes. |
| `product_package.dart` | Entidad inmutable `ProductPackage` que representa una presentación/empaque y su equivalencia. | En `Product`, formularios de catálogo y registro de movimientos. |
| `person.dart` | Entidad inmutable `Person` para etiquetar consumos o ventas. | En catálogos, movimientos y reportes por personal. |

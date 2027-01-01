# features/catalogs/domain/entities

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `category.dart` | Entidad inmutable `Category` del catálogo global con descripción opcional. | En dominio, repositorios y UI de catálogos, filtros e inventario. |
| `package.dart` | Entidad inmutable `Package` del catálogo global de presentaciones reutilizables con descripción y estado activo. | En catálogos, asignación de presentaciones a productos y sección Presentaciones. |
| `product.dart` | Entidad inmutable `Product` con unidad base, decimales, precio de venta y presentaciones asignadas. | En catálogos, puntos de servicio, movimientos y reportes. |
| `product_package.dart` | Entidad inmutable `ProductPackage` que vincula una presentación del catálogo a un producto con su equivalencia en unidad base. | En `Product`, acción de presentaciones y registro de movimientos. |
| `person.dart` | Entidad inmutable `Person` para etiquetar consumos o ventas. | En catálogos, movimientos y reportes por personal. |

# `inventory/presentation/widgets`

Widgets compartidos entre sub-módulos de Inventario (y Ventas rápidas) más subcarpetas específicas (`stock/`, `products/`, `packages/`, `variants/`, `categories/`).

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalog_cards.dart` | Tarjetas compartidas para listados móviles de productos, categorías y personal. | En `ProductsView`, `CategoriesView` y `PeopleView`. |
| `quick_sale_person_section.dart` | Sección selector de persona para operaciones rápidas y movimientos. | En `QuickSaleSheet` y `MovementBottomSheet`. |
| `quick_sale_sheet.dart` | Modal adaptativo para devoluciones de cliente, uso interno, compras o surtido rápido. | En `InventoryDashboardView` y `SalesView`. |

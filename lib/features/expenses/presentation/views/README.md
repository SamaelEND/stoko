# features/expenses/presentation/views

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `expenses_hub_view.dart` | Contenedor del módulo con 2 sub-secciones (`Gastos`, `Categorías`) y `NavigationBar` inferior en móvil. | Ruta `/expenses` en `app_router.dart`. |
| `expenses_dashboard_view.dart` | Historial del punto con pastilla local, búsqueda, `ExpenseFilterAnchor`, `ExpenseSummaryCard`, tabla en escritorio y cards en móvil, detalle, formulario y eliminación confirmada. | Sub-sección `Gastos` del hub. |
| `expense_categories_view.dart` | CRUD adaptativo de categorías de gasto con búsqueda (nombre, código y descripción), filtro de visibilidad, tabla/cards con descripción, formulario con código autogenerado y confirmación al desactivar. | Sub-sección `Categorías` del hub. |

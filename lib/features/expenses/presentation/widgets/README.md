# features/expenses/presentation/widgets

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `expense_filter_anchor.dart` | Panel de filtros adaptativo de gastos (compatible con `MenuAnchor`, sin `LayoutBuilder`): período (`AppPeriodFilterSection`), categorías, personas y sesiones con `AppFilterCheckRow` multi-selección. | En `ExpensesDashboardView` junto a `SmartSearchBar`. |
| `expense_form_dialog.dart` | Formulario adaptativo de alta/edición con concepto, monto (`Money.parse`), categoría (muestra la descripción de la categoría elegida como ayuda), persona que gastó, registrado por y notas; entrega `ExpenseFormValues`. | Desde `ExpensesDashboardView` y su detalle. |
| `expense_detail_sheet.dart` | Detalle del gasto con `showAppDetailSheet` + `AppDetailLayout` y acciones editar/eliminar. | Al tocar un gasto en la lista o tabla. |
| `expense_cards.dart` | `ExpenseCard` móvil y `ExpenseSummaryCard` (total del período + conteo + chips por categoría). | En `ExpensesDashboardView`. |
| `expenses_table.dart` | Tabla de escritorio/tablet con concepto, categoría, monto, persona, registró y fecha. | En `ExpensesDashboardView` cuando `!isCompact`. |
| `expense_category_form_dialog.dart` | Formulario adaptativo de categoría de gasto con nombre, descripción opcional (máx. 120), código autogenerado en vivo y switch de activo al editar. | Desde `ExpenseCategoriesView`. |
| `expense_category_widgets.dart` | `ExpenseCategoriesTable` y `ExpenseCategoryCard` para la vista de categorías de gasto, mostrando la descripción como línea secundaria. | En `ExpenseCategoriesView`. |

# features/expenses/domain/entities

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `expense.dart` | Entidad `Expense` con `Money`, categoría, personas atribuida/registradora, sesión opcional y `effectiveDate` para agrupar por día de apertura. | En listas, detalle, resumen y formulario de gastos. |
| `expense_category.dart` | Entidad `ExpenseCategory` (código, nombre, descripción opcional, estado activo y `createdAt`). | En el catálogo de categorías de gasto y dropdowns del formulario. |
| `expense_summary.dart` | Entidades `ExpenseSummary` y `ExpenseCategoryTotal` para el total del período y el desglose por categoría. | En `ExpenseSummaryCard` y estado del cubit. |

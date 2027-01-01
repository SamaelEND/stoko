# features/expenses/domain/usecases

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `expense_usecases.dart` | Casos de uso `GetExpenses`, `GetExpenseSummary`, `CreateExpense`, `UpdateExpense` y `DeleteExpense`; valida punto, concepto, monto positivo y categoría, y normaliza la nota. | En `ExpensesCubit` y pruebas unitarias. |
| `expense_category_usecases.dart` | Casos de uso `GetExpenseCategories`, `GetExpenseCategoryCodes`, `CreateExpenseCategory` y `UpdateExpenseCategory`; normaliza nombre a Title Case, código a mayúsculas y descripción opcional (recorta, colapsa espacios, vacío → `null`, máx. 120 caracteres). | En `ExpensesCubit` (sección de categorías) y pruebas unitarias. |

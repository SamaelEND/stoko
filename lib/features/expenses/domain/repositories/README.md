# features/expenses/domain/repositories

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `expenses_repository.dart` | Contrato `ExpensesRepository` (gastos, resumen y categorías) y sus `Params` (`CreateExpenseParams`, `UpdateExpenseParams`, `ExpenseFilterParams`, `CreateExpenseCategoryParams`, `UpdateExpenseCategoryParams`). | Implementado por `ExpensesRepositoryImpl` e inyectado en UseCases del módulo Gastos. |

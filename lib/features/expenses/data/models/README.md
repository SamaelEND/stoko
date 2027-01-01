# features/expenses/data/models

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `expense_mappers.dart` | Mappers puros entre filas Drift (`ExpenseData`, `ExpenseCategoryData`, `ExpenseDaoRow`), `*DaoParams` y Entities; convierte `Money` $\leftrightarrow$ centavos y arma el `ExpenseSummary`. | En `ExpensesRepositoryImpl`. |

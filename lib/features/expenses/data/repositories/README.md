# features/expenses/data/repositories

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `expenses_repository_impl.dart` | Implementa `ExpensesRepository` sobre `ExpensesDao`: CRUD de gastos/categorías, resumen por categoría, validación de nombres y códigos únicos y mapeo de errores SQLite/FK. | Registrado en `lib/core/di/injection.dart` como `ExpensesRepository`. |

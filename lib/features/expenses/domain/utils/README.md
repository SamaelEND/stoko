# features/expenses/domain/utils

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `expense_category_code_generator.dart` | Normaliza, sugiere y resuelve códigos `<PREFIJO>-NNN` de categorías de gasto reutilizando `CategoryCodeGenerator`. | En `ExpensesRepositoryImpl` y en el formulario de categorías de gasto. |

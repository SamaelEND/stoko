# core/error

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `failures.dart` | Define la jerarquía inmutable `Failure` (`ValidationFailure`, `DatabaseFailure`, `NotFoundFailure`, `UnexpectedFailure`). | En repositorios, casos de uso y Cubits para modelar fallos esperados. |
| `result.dart` | Define `Result<T>` (`Success`, `FailureResult`) para retornos tipados sin dependencias externas. | En contratos de repositorios y casos de uso. |

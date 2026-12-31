# core/di

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `injection.dart` | Configura `get_it` (`getIt`) registrando `AppDatabase`, DAOs, repositorios, casos de uso y Cubits. | Al iniciar la app (`main.dart`) y en pruebas que resuelvan dependencias. |

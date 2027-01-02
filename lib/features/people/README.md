# `people`

Módulo de gestión de Personal (responsables de turno, uso interno y clientes frecuentes).

| Carpeta | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `domain/` | Entidad `Person` y casos de uso de personal (`person_usecases.dart`). | En `CatalogsCubit`, Ventas, Inventario y Reportes. |
| `presentation/` | Vista `PeopleView` y diálogo `PersonFormDialog`. | En la ruta `/people`. |

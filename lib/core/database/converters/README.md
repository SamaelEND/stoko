# core/database/converters

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `quantity_mapper.dart` | Convierte `Quantity` ↔ `int` (milésimas `× 1000`) usando aritmética exacta. | En la capa de datos al mapear filas de Drift y parámetros `*DaoParams`. |
| `money_mapper.dart` | Convierte `Money` ↔ `int` (centavos `× 100`) usando aritmética exacta. | En la capa de datos al mapear costos totales de movimientos entre Drift y el dominio. |

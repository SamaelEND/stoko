# core/value_objects

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `quantity.dart` | Value Object inmutable `Quantity` basado en `Decimal` (escala 3). | En entidades de dominio, casos de uso y UI para representar stock y movimientos sin `double`. |
| `money.dart` | Value Object inmutable `Money` basado en `Decimal` (escala 2). | En entidades de dominio, costos opcionales de compra y resúmenes sin `double`. |

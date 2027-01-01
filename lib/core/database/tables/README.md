# core/database/tables

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `categories_table.dart` | Tabla Drift `Categories` con nombre único y borrado lógico. | En `AppDatabase`, `CatalogsDao` y queries de filtrado. |
| `products_table.dart` | Tabla Drift `Products` con FK a `Categories` y empaque principal legacy. | En `AppDatabase`, `CatalogsDao`, `MovementsDao` y `ReportsDao`. |
| `product_packages_table.dart` | Tabla Drift `ProductPackages` para múltiples presentaciones/empaques por producto. | En `AppDatabase`, `CatalogsDao` e inventario al seleccionar presentación. |
| `people_table.dart` | Tabla Drift `People` con nombre único y estado activo. | En `AppDatabase`, `CatalogsDao`, `MovementsDao` y `ReportsDao`. |
| `service_points_table.dart` | Tabla Drift `ServicePoints` con auto-referencia `originPointId`. | En `AppDatabase`, `ServicePointsDao` y operaciones de continuidad. |
| `point_stocks_table.dart` | Tabla Drift `PointStocks` con clave única `(servicePointId, productId)`. | En `AppDatabase`, `ServicePointsDao` y `MovementsDao`. |
| `movements_table.dart` | Tabla Drift `Movements` para trazabilidad inmutable de stock, costos en centavos, `sessionId` y `shiftId` opcionales. | En `AppDatabase`, `MovementsDao` y `ReportsDao`. |
| `reconciliation_snapshots_table.dart` | Tabla Drift `ReconciliationSnapshots` para historial persistido de cuadres por categoría. | En `AppDatabase` y `ReportsDao`. |
| `work_sessions_table.dart` | Tabla Drift `WorkSessions` para sesiones de trabajo (jornadas) por punto de servicio. | En `AppDatabase` (v1), `WorkSessionsDao`, `MovementsDao` y `ServicePointsDao`. |
| `work_shifts_table.dart` | Tabla Drift `WorkShifts` para turnos (relevos) dentro de una sesión de trabajo, con responsable opcional (`personId`). | En `AppDatabase` (v1), `WorkSessionsDao`, `MovementsDao` y `ServicePointsDao`. |
| `expense_categories_table.dart` | Tabla Drift `ExpenseCategories` (código único, nombre único, descripción opcional, estado activo y `createdAt`) para clasificar gastos (v2). | En `AppDatabase` (v2), `ExpensesDao` y el módulo Gastos. |
| `expenses_table.dart` | Tabla Drift `Expenses` con monto en centavos, FKs a categoría de gasto, punto, persona atribuida, persona que registró y sesión opcional (`ON DELETE SET NULL`) (v2). | En `AppDatabase` (v2), `ExpensesDao` y el módulo Gastos. |

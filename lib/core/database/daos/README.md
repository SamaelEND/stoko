# core/database/daos

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `catalogs_dao.dart` | DAO y `*DaoParams` para CRUD de categorías (con descripción), presentaciones, productos (identidad), precio de venta independiente, asignaciones de presentaciones por producto y personal. | En repositorios de catálogos y pruebas de integridad. |
| `service_points_dao.dart` | DAO y `*DaoParams` para puntos de servicio y consulta de saldos. | En repositorios de puntos de servicio e inventario. |
| `movements_dao.dart` | DAO transaccional para registrar movimientos y ventas multi-línea (`recordSale`), consultar movimientos y actualizar `point_stocks` de forma atómica. | En repositorios de inventario, bitácora y Punto de Venta. |
| `movements_dao_consolidation.dart` | Operaciones transaccionales de asignación y consolidación de stock entre variantes y stock general. | Re-exportado / usado por `MovementsDao`. |
| `movements_dao_params.dart` | `*DaoParams` tipados para movimientos, ventas y ajustes. | En `MovementsDao` y mappers de inventario. |
| `variants_dao.dart` | DAO transaccional de atributos/valores de variante, variantes por producto, consulta de uso y propagación de etiquetas. | En `VariantsRepositoryImpl` y `CatalogsRepositoryImpl`. |
| `variants_dao_params.dart` | `*DaoParams` tipados del módulo de variantes, re-exportados por `variants_dao.dart`. | En `VariantsDao` y mappers de variantes. |
| `reports_dao.dart` | DAO con agregaciones SQL exactas en milésimas y centavos (totales por producto y consumo por personal). | En repositorios de reportes y cuadrante de cuadre. |
| `work_sessions_dao.dart` | DAO transaccional para abrir, cerrar y listar sesiones de trabajo por punto de servicio. | En `ServicePointsRepositoryImpl` y pruebas de sesiones. |
| `expenses_dao.dart` | DAO de gastos y categorías de gasto: CRUD, inserción transaccional con auto-asociación a la sesión abierta, filtros por período (fecha efectiva `COALESCE(opened_at, created_at)`) y agregados por categoría. | En `ExpensesRepositoryImpl` y pruebas de gastos. |
| `expenses_dao_params.dart` | `*DaoParams` y filas tipadas de consulta (`ExpenseDaoRow`, `ExpenseCategoryTotalDaoRow`) del módulo de gastos, re-exportados por `expenses_dao.dart`. | En `ExpensesDao`, mappers y repositorio de gastos. |

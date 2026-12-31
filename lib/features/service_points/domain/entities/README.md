# features/service_points/domain/entities

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `service_point_status.dart` | Enum `ServicePointStatus` (`active`, `closed`) y mapeo SQL. | En `ServicePoint`, DAOs y filtros de estado. |
| `service_point.dart` | Entidad inmutable `ServicePoint` para lugares, eventos o jornadas. | En dominio, repositorio, Cubit y pantallas de puntos de servicio. |
| `carry_over_mode.dart` | Enum `CarryOverMode` (3 modalidades de inicio) y `CarryOverCandidate` para arrastre selectivo. | Al crear un punto de servicio arrastrando sobrante de un punto previo. |
| `work_session.dart` | Entidad inmutable `WorkSession` para sesiones de trabajo (jornadas) dentro de un punto de servicio. | En dominio, repositorio, `ReportsCubit`, Ventas y Reportes. |
| `work_shift.dart` | Entidad inmutable `WorkShift` para turnos (relevos) dentro de una sesión de trabajo con responsable opcional. | En dominio, repositorio, `ReportsCubit`, Ventas y filtros de Reportes. |

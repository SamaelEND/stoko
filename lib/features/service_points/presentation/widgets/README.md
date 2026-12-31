# features/service_points/presentation/widgets

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `service_point_card.dart` | Tarjeta de punto de servicio con badge de estado, indicador `En uso`, origen y acciones rápidas. | Dentro de `CardGrid` en `ServicePointsView`. |
| `create_service_point_dialog.dart` | Formulario adaptativo para crear un punto eligiendo una de las 3 modalidades y arrastre selectivo. | Desde `ServicePointsView`. |
| `work_session_filter_section.dart` | Estado `WorkSessionFilter`, formateador de etiqueta y sección reutilizable de filtro por sesión para `AppFilterPanelFrame`. | En `SalesFilterAnchor`, `MovementLogFilterPanel` y `PersonConsumptionTab`. |

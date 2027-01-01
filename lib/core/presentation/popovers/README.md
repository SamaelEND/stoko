# core/presentation/popovers

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `adaptive_filter_anchor.dart` | Botón `Filtros` con contador que despliega popover anclado (`MenuAnchor`) en tablet/desktop y `BottomSheet` en móvil/`isShort`; acorta su etiqueta con elipsis cuando el ancho es acotado. | Al lado de cada `SmartSearchBar` en listados de catálogos, puntos de servicio e inventario. |
| `app_action_popover.dart` | Menú desplegable de acciones (`MenuAnchor` + `AppPopoverAction`) reutilizable. | Botón de tres puntos en `ReportsView` y futuros menús de acciones. |
| `app_date_filter_section.dart` | Sección reutilizable de filtro por un solo día (`Todas`, `Hoy`, `Ayer`, `Elegir fecha`) para paneles `AppFilterPanelFrame`. | En `SalesHistoryFilterPanel` y `MovementLogFilterPanel`. |
| `app_period_filter_section.dart` | Sección reutilizable de filtro por período (`Hoy`, `Semana`, `Mes`, `Año` y `Elegir rango` personalizado) para paneles `AppFilterPanelFrame`. | En `ExpenseFilterAnchor` del módulo Gastos. |
| `app_filter_panel_components.dart` | Bloques reutilizables de panel de filtros (`AppFilterPanelFrame`, `AppFilterSectionLabel`, `AppFilterSegmentedBar`, `AppFilterCheckRow`, `AppFilterAccordionSection`). | Dentro de `AdaptiveFilterAnchor.contentBuilder` y modales de exportación. |

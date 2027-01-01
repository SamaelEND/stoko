# core/presentation/widgets

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `content_bounds.dart` | Centra y limita el ancho útil máximo en pantallas amplias. | Envolviendo el contenido principal de cada vista. |
| `card_grid.dart` | Cuadrícula responsive de tarjetas con ancho estándar unificado (`300 dp`) y sensible al escalado de texto. | En listados de catálogos, inventario y puntos de servicio. |
| `smart_search_bar.dart` | Barra de búsqueda reutilizable (48dp, `bodyMedium` 14px). | En cabeceras de catálogos, inventario, ventas y bitácora. |
| `smart_dropdown_field.dart` | Dropdown desplegable estándar y buscable (`maxMenuHeight = 260`, scroll interno, validación). | Base para `MexicoTimezoneDropdown`, `QuickSaleSheet` y cualquier selector desplegable. |
| `generic_empty_state.dart` | Estado vacío o de error con icono, mensaje y botón de acción/Reintentar. | En cualquier vista con carga de datos. |
| `app_desktop_sidebar.dart` | Sidebar unificado con grupos desplegables para escritorio fijo y `Drawer` móvil. | En `_AppAdaptiveShell` dentro de `app_router.dart`. |
| `app_sidebar_items.dart` | Componentes internos `CollapsibleSidebarGroup` y `SidebarNavItem` del sidebar. | En `app_desktop_sidebar.dart`. |
| `mobile_shell_drawer.dart` | `MobileShellDrawerScope` y botón hamburguesa `☰` para abrir el `Drawer` móvil. | En `_AppAdaptiveShell` y `AppPageHeader`. |
| `service_point_switcher_pill.dart` | Pastilla verde de Punto de Servicio: con `onSelected` permite cambio local en Existencias/Reportes; sin `onSelected` opera en solo lectura (Ventas). | En `AppPageHeader` en Existencias, Reportes y Ventas (solo lectura). |
| `app_page_header.dart` | Cabecera unificada con breadcrumb, título, pastilla de punto, `titleBadges` opcionales y acciones. | En Ventas, Inventario, Reportes, Puntos de Servicio y Catálogos. |
| `app_list_toolbar.dart` | Barra de herramientas con conteo, búsqueda y filtros; apila búsqueda/filtro en modo compacto con texto grande o ancho mínimo. | En listados de Inventario, Puntos de Servicio, Catálogos y Ventas. |
| `app_data_list_card.dart` | `AppDataListCard` con pie opcional, altura mínima uniforme y feedback táctil `AppPressable`. | En tarjetas de catálogos, inventario, ventas y reportes. |
| `app_data_table_card.dart` | `AppDataTableCard` que encapsula `Card` + scroll horizontal + `DataTable` con encabezados escalables al 200 %. | En tablas de escritorio de Reportes (`Corte`, `Bitácora`, `Consumos`) y otras vistas tabulares. |
| `app_pressable.dart` | Átomo interactivo con feedback de presión (`scale(0.97)`) y soporte de reduce motion. | Integrado en `AppDataListCard` y tarjetas clicables. |
| `mexico_timezone_dropdown.dart` | Dropdown buscable de zonas horarias de México (sin acentos y por coincidencias parciales). | En `CreateServicePointDialog` al crear un Punto de Servicio. |
| `app_speed_dial_fab.dart` | FAB móvil reutilizable (botón directo con 1 acción o tarjetitas desplegables con 2+ acciones). | En Inventario, Catálogo, Categorías, Personal y Puntos en móvil. |
| `stoko_logo.dart` | Logo oficial de Stoko generado desde `stoko_logo.svg` con cambio automático entre variante clara y oscura. | En el header del sidebar (`AppDesktopSidebar`) junto al nombre de la app. |

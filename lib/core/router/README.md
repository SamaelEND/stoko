# core/router

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `app_navigation_routes.dart` | Centraliza las rutas declarativas de Stoko (incluidas sub-secciones de Inventario y Reportes) para evitar strings sueltos. | En `app_router.dart` y llamadas `context.go` / `context.push`. |
| `app_router.dart` | Configura `GoRouter` con `ShellRoute` y el `Scaffold` adaptable único con grupos desplegables (Inventario y Reportes). | En `MaterialApp.router` (`main.dart`) y tests de navegación. |

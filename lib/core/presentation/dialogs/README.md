# core/presentation/dialogs

| Archivo | Qué hace | Dónde/cuándo se utiliza |
| :--- | :--- | :--- |
| `app_dialog.dart` | `showAppDialog`, `AppDialog`, `AppModalLayout` y `AppModalScope`: diálogo unificado con header, subtítulo, error en línea, cuerpo y footer; soporta pantalla completa en móvil (`fullScreenOnMobile`), acción opcional en cabecera (`headerAction`) y oculta `×`/`Cancelar` dentro de BottomSheets móviles. | Base única para todos los diálogos, formularios y hojas modales de la app. |
| `app_confirm_dialog.dart` | Diálogo de confirmación sobre `AppDialog` para acciones sensibles o irreversibles (cerrar punto, aplicar conteo, restaurar respaldo). | Antes de ejecutar mutaciones irreversibles. |

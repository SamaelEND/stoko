# AGENTS.md — Reglas de Desarrollo para Stoko

Consulta [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) como fuente de verdad antes de escribir o modificar código. Usa la versión de Flutter declarada en `.fvmrc` (`fvm flutter` / `fvm dart`).

---

## 1. Disciplina de Ejecución

1. **Cambios enfocados:** Implementa únicamente el alcance solicitado con el cambio más pequeño y claro que resuelva el problema completo, sin sobre-ingeniería ni trabajo especulativo fuera de alcance.
2. **Compuertas de verificación obligatorias:** Ningún cambio se considera terminado hasta que pasen sin errores:
   - `fvm dart run build_runner build --delete-conflicting-outputs` (si hubo cambios en Drift o generadores).
   - `fvm dart format --output=none --set-exit-if-changed <archivos>`
   - `fvm flutter analyze` (cero errores y cero warnings evitables).
   - `fvm flutter test` (100% de los tests en verde).
3. **Sin suposiciones silenciosas:** Si hay ambigüedad o conflicto en reglas de negocio o convenciones, detente y pregunta antes de inventar comportamiento.

---

## 2. Arquitectura (Clean Architecture + DDD)

1. **Flujo unidireccional estricto:** Toda operación debe seguir esta cadena sin saltar capas:
   `View (Widget) → BLoC/Cubit → UseCase → Repository (Interface/Impl) → Drift DAO → SQLite`
2. **Estructura por feature (`lib/features/<feature>/`):**
   - `domain/`: `entities/`, `repositories/` (contratos abstractos), `usecases/`.
   - `data/`: `models/` (mappers Drift Row $\leftrightarrow$ Entity y `*DaoParams`), `repositories/` (implementaciones).
   - `presentation/`: `cubit/` (o `bloc/`), `pages/` (entrada y provisión de Cubits/BLoCs), `views/` (pantallas), `widgets/` (piezas reutilizables de la feature).
3. **Aislamiento total de capas:**
   - **Prohibido** importar `package:drift/drift.dart`, `package:flutter/material.dart`, `package:material_ui/material_ui.dart` o infraestructura en `domain/`.
   - **Prohibido** importar `package:drift/drift.dart` en `presentation/`.
4. **Retorno obligatorio en Entities:** Los DAOs devuelven modelos de Drift solo a `data/`; los Repositorios siempre mapean y devuelven `Entities` puras del dominio. Nunca exponer `*Data` o `*Companion` hacia `domain/` ni `presentation/`.
5. **Parámetros tipados al DAO:** Enviar datos al DAO mediante `*DaoParams` o `Companions` construidos desde ellos, evitando listas largas de parámetros posicionales.
6. **Cero lógica de negocio en la UI:** Los widgets solo despachan acciones al Cubit/BLoC y renderizan estados inmutables (`final` + `Equatable`). Ningún cálculo de stock, conversión de empaques o validación de inventario vive en un Widget.
7. **Inyección de dependencias:** Registrar y resolver DAOs, Repositorios, UseCases y Cubits con `get_it` en `lib/core/di/injection.dart`.

---

## 3. Precisión, Datos y Base de Datos (SQLite / Drift)

1. **Prohibido usar `double` para stock o dinero:**
   - En `domain/` y `presentation/`: Value Objects inmutables sobre `Decimal` — cantidades con escala 3 y montos con escala 2 (`Money.parse` interpreta comas como separador de miles y punto como decimal, admitiendo hasta 4 decimales de entrada redondeados a escala 2).
   - En SQLite / Drift: `IntColumn` en milésimas ($\times 1000$) para cantidades y en centavos ($\times 100$) para costos y precios de venta.
2. **Trazabilidad inmutable y transacciones atómicas:**
   - Nunca editar el stock de un punto directamente sin registrar el movimiento correspondiente.
   - Toda operación que altere stock y movimientos (compras, traspasos, devoluciones a bodega, ventas, devoluciones de cliente a stock o merma, uso interno, merma, ajustes manuales y arrastre de inventario inicial) **debe** ejecutarse dentro de `db.transaction(() async { ... })` en el DAO.
3. **Existencias por Punto de Servicio:**
   - Un producto del catálogo global no aparece en **Existencias** de un punto hasta registrar su primera compra o movimiento en ese punto (`hasPointStock`); una vez registrado, sigue visible aunque su saldo llegue a `0`.
4. **Formato estándar de fechas, sesiones y normalización de texto:**
   - Toda fecha visible en UI, filtros, reportes, CSV y PDF usa `Formatters.formatDate` (`dd/mmm/yyyy`, ej. `30/dic/2026`) y `Formatters.formatDateTime` (`30/dic/2026 19:46`) con la zona horaria del punto.
   - Los formatos numéricos se reservan exclusivamente para SQLite y sellos de nombres de archivo (`Formatters.formatFileTimestamp`, `yyyyMMdd_HHmm`).
   - **Fecha operativa por sesión:** al filtrar por día (`DayFilter`) en `Historial de ventas` o `Bitácora`, todo movimiento ligado a una sesión usa `session.openedAt` (en la zona horaria del punto) para que jornadas que cruzan medianoche se agrupen en el día de apertura; sin sesión, usa `createdAt`.
   - **Sesiones de trabajo y turnos (`work_sessions` → `work_shifts`):** una sesión representa la jornada completa y puede contener múltiples turnos/relevos (`work_shifts`). Al iniciar sesión o cambiar de turno es obligatorio elegir a una persona activa con `canAttend == true` (default `true` al crear personal; si no existe ninguna, guiar a Personal). `work_shifts.personId` identifica **quién atiende el turno** y **no afecta** a `movements.personId`, que permanece independiente para el cliente en ventas (por defecto **Cliente general**) o para uso interno. En filtros de Reportes, al seleccionar una sesión se despliegan debajo sus turnos para filtrar la jornada completa o turnos específicos.
   - **Normalización Title Case:** al guardar Categorías, Productos, Presentaciones, Personal/alias y Puntos de servicio, normalizar nombres con `TextNormalizer.toTitleCase` en el `UseCase`.
5. **Respaldo y restauración segura (`.db`):**
   - Antes de exportar el archivo `.db`, ejecutar `await customStatement('PRAGMA wal_checkpoint(TRUNCATE);');`.
   - Al restaurar, validar cabecera SQLite, `PRAGMA integrity_check`, `PRAGMA user_version == 2` y las 13 tablas del esquema de Stoko antes de reemplazar la base activa y reiniciar `AppDatabase`.

---

## 4. Sistema Visual, UI Mobile-First y Reutilización

Stoko define su identidad visual y base de componentes reutilizables en `lib/core/`, adaptados a operación local rápida:

1. **Paleta y tokens (`lib/core/theme/`):**
   - `AppPalette`: marca azul (`#3B82F6` / `#2563EB`), semánticos (`#16A34A` éxito, `#F59E0B` alerta, `#EF4444` error/merma, `#0EA5E9` info), superficies Light (escala Slate `#F1F5F9` / `#FFFFFF`) y Dark (escala Midnight `#0C1220` / `#131A2B`).
   - `AppTokens`: `AppInsets` (`4, 8, 12, 16, 24, 32, 48`), `AppRadii` (`chip: 8, button: 10, field: 12, card: 12, fab: 16, dialog: 16, sheet: 28, pill: 999`) y `AppLayout`.
   - `AppTheme` (claro y oscuro Material 3) + `AppCustomColors` (`ThemeExtension`).
   - **Prohibido** hardcodear colores (`Color(...)`), `fontSize`, radios o márgenes sueltos en pantallas.
2. **Reutilización obligatoria (`lib/core/presentation/`):**
   - Buscar y reutilizar **obligatoriamente** los componentes en `lib/core/presentation/` (`dialogs/`, `sheets/`, `popovers/`, `widgets/`) y `lib/core/theme/` antes de crear piezas nuevas.
   - **Modales, hojas, detalles y confirmaciones:** todo formulario, hoja o confirmación en `lib/features/` debe construirse con `showAppDialog` + `AppDialog`, `showAppBottomSheet` + `AppModalLayout`, `showAppDetailSheet` + `AppDetailLayout` o `showAppConfirmDialog`. **Prohibido** invocar `showDialog` / `showModalBottomSheet` directamente desde `lib/features/` o reconstruir manualmente headers, footers o banners de error (`errorContainer`) que ya proveen `AppDialog` y `AppModalLayout` (`errorMessage`).
   - **Notificaciones adaptativas (`NotificationUtils`):** toda notificación de éxito, error, información o advertencia en `lib/features/` debe emitirse mediante `context.showNotificationSuccess` / `showNotificationError` / `showNotificationInfo` / `showNotificationWarning` (`lib/core/utils/extensions/notification_utils.dart`), que renderiza con `toastification` sobre el `Overlay` raíz siempre **debajo del `AppBar` o `AppPageHeader`** (banner compacto arriba al centro en móvil/`isShort` y toast arriba a la derecha en tablet, escritorio y monitor, independiente del teclado, `NavigationBar`, `FAB` y `Scaffold` anidados). **Prohibido** invocar `ScaffoldMessenger.of(context).showSnackBar` directamente desde `lib/features/`.
   - **Catálogo oficial del core:** `AppDialog`, `AppModalLayout`, `showAppDialog`, `showAppBottomSheet`, `showAppDetailSheet`, `AppDetailLayout`, `showAppConfirmDialog`, `NotificationUtils`, `AdaptiveFilterAnchor`, `AppFilterPanelFrame`, `AppFilterSegmentedBar`, `AppFilterCheckRow`, `AppFilterAccordionSection`, `AppDateFilterSection`, `AppActionPopover`, `AppPageHeader`, `AppListToolbar`, `AppDataListCard`, `AppDataTableCard`, `ServicePointSwitcherPill`, `SmartSearchBar`, `SmartDropdownField`, `GenericEmptyState`, `CardGrid`, `ContentBounds` y `AppSpeedDialFab`.
3. **Alcance del Punto de Servicio (Global vs. Local):**
   - El **Punto de Servicio global** de toda la aplicación **solo** puede cambiarse desde **Configuración › Puntos de servicio** (`ServicePointsCubit.selectActivePoint`).
   - En **Inventario (Existencias)** y **Reportes**, la pastilla `ServicePointSwitcherPill` en `AppPageHeader` opera **estrictamente en ámbito local** (estado `_localPointId` de esa vista): cambiar el punto ahí **nunca** debe modificar `ServicePointsCubit` ni propagarse a Ventas, a la otra vista ni a Configuración.
   - En vistas que leen cubits compartidos (`InventoryCubit`, `ReportsCubit`), validar `state.servicePointId == activePoint.id` antes de renderizar datos para evitar fugas visuales entre puntos.
4. **Diseño orientado a operación rápida (mobile-first):**
   - Navegación principal con sidebar unificado (`AppDesktopSidebar`) fijo en escritorio/tablet y montado en `Drawer` para móvil (`< 600 dp` o `isShort`), más `NavigationBar` inferior para sub-secciones móviles de Inventario y Reportes.
   - Cabecera (`AppPageHeader`) limpia con pastilla de Punto de Servicio solo en vistas con selector local explícito (`onServicePointSelected`), barra de búsqueda (`SmartSearchBar`) y filtro adaptativo (`AdaptiveFilterAnchor`).
   - **Tablas en escritorio vs. Cards en móvil:** en escritorio/tablet (`!context.isCompact`) usar `AppDataTableCard` en **Existencias**, **Productos**, **Categorías**, **Personal** y **Reportes** (`Corte`, `Historial de ventas`, `Bitácora`, `Consumos`); en móvil (`context.isCompact`) usar tarjetas compactas (`CardGrid` / `AppDataListCard`).
   - **Vistas de detalle:** usar `showAppDetailSheet` + `AppDetailLayout` (panel lateral derecho en escritorio/tablet y vista de pantalla completa con `AppBar` en móvil). Al editar desde el detalle, cerrar primero el detalle antes de abrir el diálogo de edición.
   - **Confirmaciones obligatorias:** toda acción sensible de estado (activar/desactivar en Productos, Categorías o Personal; cerrar sesión de trabajo o punto de servicio) debe confirmarse con `showAppConfirmDialog` tanto en móvil como en escritorio.
   - **Convención de filtros:** `AppFilterCheckRow` (checkbox) siempre permite **selección múltiple**; las opciones excluyentes usan `AppFilterSegmentedBar`. Los popovers de filtro mantienen ancho estático, altura máxima con scroll interno y encabezados sin saltos de layout.
   - Áreas táctiles mínimas de `48×48 dp`, texto escalable hasta `200%` sin `RenderFlex overflow`, `SafeArea` y contraste Material 3 en claro y oscuro.
   - Toda vista con datos maneja los 4 estados: **cargando**, **vacío**, **error con Reintentar** y **con datos**.

---

## 5. Alcance Estricto (Qué NO Hacer)

1. **No agregar autenticación:** sin login, contraseñas, PINs ni roles (operador único).
2. **No agregar nube ni red:** 100% offline-first local; sin APIs REST, Firebase, Supabase ni sincronización remota.
3. **No agregar facturación ni caja compleja:** el costo en compras es opcional; sin impuestos, descuentos, tickets fiscales ni cuentas por cobrar.
4. **No agregar dependencias sin aprobación:** usar únicamente las definidas en `docs/ARCHITECTURE.md`. Cero librerías externas de layout/escalado (`flutter_screenutil`, `sizer`, etc.).
5. **Nunca:**
   - Editar a mano archivos generados (`*.g.dart`, `*.freezed.dart`, etc.).
   - Silenciar advertencias con `// ignore:` ni saltar tests (`skip: true`) para quedar en verde.

---

## 6. Estándares de Código, Calidad y Documentación

1. **Tamaño máximo:** limitar cada archivo manual creado o modificado (incluidas pruebas) a **500 líneas** después de `fvm dart format`. Dividir por responsabilidad en `views/`, `widgets/` o `lib/core/`.
2. **`const` y comentarios:** usar `const` siempre que Dart/Flutter lo permita. Comentarios breves en español explicando el *porqué* de bloques relevantes (sin comentar obviedades).
3. **Idioma:**
   - Interfaz de usuario, mensajes, reportes y comentarios: **español**.
   - Identificadores de código (clases, métodos, variables, archivos, tablas y columnas SQLite): **estrictamente en inglés**.
4. **Pruebas y validación UI:** acompañar cada cambio no trivial con pruebas reales — Value Objects y mappers (`Decimal` $\leftrightarrow$ `int`), DAOs y transacciones con `NativeDatabase.memory()`, UseCases/Cubits con `mocktail` y `bloc_test`, y pruebas responsive de layout/overflow desde móvil (`360×640`) hasta escritorio/monitor con texto a `1.0x` y `2.0x`.
5. **Documentación por carpeta (`README.md`):** al crear o modificar archivos en una carpeta de `lib/`, crear o actualizar su `README.md` con una tabla breve (`Archivo | Qué hace | Dónde/cuándo se utiliza`).

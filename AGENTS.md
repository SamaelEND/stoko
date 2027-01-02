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
4. **Retorno obligatorio en Entities y `Result<T>`:** Los DAOs devuelven modelos de Drift solo a `data/`; los Repositorios siempre mapean y devuelven `Entities` puras del dominio (o `Result<T>` con `Success` / `FailureResult` en `lib/core/error/result.dart`). Nunca exponer `*Data` o `*Companion` hacia `domain/` ni `presentation/`.
5. **Parámetros tipados al DAO:** Enviar datos al DAO mediante `*DaoParams` o `Companions` construidos desde ellos, evitando listas largas de parámetros posicionales.
6. **Cero lógica de negocio en la UI:** Los widgets solo despachan acciones al Cubit/BLoC y renderizan estados inmutables (`final` + `Equatable`). Ningún cálculo de stock, conversión de empaques o validación de inventario vive en un Widget.
7. **Inyección de dependencias:** Registrar y resolver DAOs, Repositorios, UseCases y Cubits con `get_it` en `lib/core/di/injection.dart` (y `catalog_dependencies.dart`).

---

## 3. Precisión, Datos y Base de Datos (SQLite / Drift)

1. **Identificadores UUID v7 e índices:**
   - Todas las 18 tablas usan `id: TextColumn` con **UUID v7 (`UuidV7.generate`, RFC 9562)** como PK ordenable cronológicamente y FKs `TextColumn`, respaldadas por índices `@TableIndex` en FKs/filtros y los 2 índices únicos parciales en `point_stocks`.
2. **Prohibido usar `double` para stock o dinero:**
   - En `domain/` y `presentation/`: Value Objects inmutables sobre `Decimal` — cantidades con escala 3 y montos con escala 2 (`Money.parse` interpreta comas como separador de miles y punto como decimal, admitiendo hasta 4 decimales de entrada redondeados a escala 2).
   - En SQLite / Drift: `IntColumn` en milésimas ($\times 1000$) para cantidades y en centavos ($\times 100$) para costos, precios de venta y gastos.
3. **Trazabilidad inmutable y transacciones atómicas:**
   - Nunca editar el stock de un punto directamente sin registrar el movimiento correspondiente.
   - Toda operación que altere stock y movimientos (compras, traspasos, devoluciones a bodega, ventas, devoluciones de cliente a stock o merma, uso interno, merma, ajustes manuales y arrastre de inventario inicial) **debe** ejecutarse dentro de `db.transaction(() async { ... })` en el DAO.
4. **Existencias, Presentaciones, Variantes y Semillas del Sistema:**
   - **Existencias por punto:** un producto del catálogo global no aparece en **Existencias** de un punto hasta registrar su primera compra o movimiento en ese punto (`hasPointStock`); una vez registrado, sigue visible aunque su saldo llegue a `0`.
   - **Presentaciones múltiples (`packages` + `product_packages`):** un producto puede asignar varias presentaciones e incluso repetir el mismo tipo con distinta equivalencia (`uniqueKeys: {productId, packageId, quantityPerPackageThousandths}`, ej. Caja de 12 y Caja de 24).
   - **Variantes y atributos opcionales:** los productos con `trackStockByVariant == true` llevan stock independiente por variante (y respaldo General cuando aplique); los atributos en `product_optional_attributes` son informativos en venta sin separar stock. Al renombrar un valor de atributo del usuario (`isSystem == false`), actualizar `product_variants.label` en transacción sin alterar `movements.variant_label` por auditoría.
   - **Semillas protegidas (`isSystem == true`):** los registros semilla (`General`/`GEN-001` en `categories`, `Servicios`/`SER-001` en `expense_categories`, `Caja` en `packages`, `Tipo` y `Estándar` en `variant_attributes`/`variant_attribute_values`) no se pueden editar ni eliminar; solo se pueden activar/desactivar.
5. **Formato estándar de fechas, sesiones, gastos y normalización de texto:**
   - Toda fecha visible en UI, filtros, reportes, CSV y PDF usa `Formatters.formatDate` (`dd/mmm/yyyy`, ej. `30/dic/2026`) y `Formatters.formatDateTime` (`30/dic/2026 19:46`) con la zona horaria del punto.
   - Los formatos numéricos se reservan exclusivamente para SQLite y sellos de nombres de archivo (`Formatters.formatFileTimestamp`, `yyyyMMdd_HHmm`).
   - **Fecha operativa por sesión:** al filtrar por día (`DayFilter`) en `Historial de ventas` o `Bitácora`, todo movimiento ligado a una sesión usa `session.openedAt` (en la zona horaria del punto) para que jornadas que cruzan medianoche se agrupen en el día de apertura; sin sesión, usa `createdAt`.
   - **Sesiones de trabajo y turnos (`work_sessions` → `work_shifts`):** una sesión representa la jornada completa y puede contener múltiples turnos/relevos (`work_shifts`). Al iniciar sesión o cambiar de turno es obligatorio elegir a una persona activa con `canAttend == true` (default `true` al crear personal; si no existe ninguna, guiar a Personal). `work_shifts.personId` identifica **quién atiende el turno** y **no afecta** a `movements.personId`, que permanece independiente para el cliente en ventas (por defecto **Cliente general**) o para uso interno. En filtros de Reportes, al seleccionar una sesión se despliegan debajo sus turnos para filtrar la jornada completa o turnos específicos.
   - **Gastos operativos (`expenses` + `expense_categories`):** cada gasto se asocia automáticamente a la sesión abierta del punto (`sessionId`), registra opcionalmente a quién se atribuye (`personId`) y quién lo registró (`registeredByPersonId`), y se filtra por período (`PeriodFilter` / `AppPeriodFilterSection`).
   - **Normalización Title Case:** al guardar Categorías (de productos y gastos), Productos, Presentaciones, Atributos/valores de variantes, Personal/alias y Puntos de servicio, normalizar nombres con `TextNormalizer.toTitleCase` en el `UseCase`.
6. **Respaldo y restauración segura (`.db`):**
   - Antes de exportar el archivo `.db`, ejecutar `await customStatement('PRAGMA wal_checkpoint(TRUNCATE);');`.
   - Al restaurar, validar cabecera SQLite, `PRAGMA integrity_check`, `PRAGMA user_version == 1` y las 18 tablas del esquema de Stoko antes de reemplazar la base activa y reiniciar `AppDatabase`.

---

## 4. Sistema Visual, UI Mobile-First y Reutilización

Stoko define su identidad visual y base de componentes reutilizables en `lib/core/`, adaptados a operación local rápida:

1. **Paleta, tipografía, movimiento y tokens (`lib/core/theme/`):**
   - `AppPalette`: marca **Verde Pavo primario** (`#0F766E` light / `#2DD4BF` dark) + **Azul Marino secundario** (`#1E3A5F` light / `#7AA2C7` dark); semánticos ajustados por tema sin ámbar (`#15803D`/`#4ADE80` éxito, `#C25E3E`/`#E0896C` alerta terracota, `#C83E4D`/`#F0717E` error/merma, `#25638F`/`#6CB4E8` info); superficies Light **Papel Frío** (`#EDF1F5` fondo / `#F8FAFC` superficie / `#17212B` texto) y Dark **Marino Grafito** (`#141B24` fondo / `#1B2430` superficie / `#E4ECF4` texto).
   - `AppTokens`: `AppInsets` (`4, 8, 12, 16, 24, 32, 48`), `AppRadii` (`chip: 8, button: 10, field: 12, card: 12, fab: 16, dialog: 16, sheet: 28, pill: 999`) y `AppLayout` (`contentMaxWidth: 1440`, `compactMaxWidth: 600`).
   - `AppTheme` (claro y oscuro Material 3, botones `FilledButton`/`OutlinedButton`/`TextButton` con `StadiumBorder`) + `AppTextTheme` (`Roboto`) + `AppCustomColors` (`ThemeExtension`) + `AppMotion` (`fast: 120ms`, `normal: 180ms`, `slow: 260ms`, curvas `enter`/`exit`/`move` y helper `motion(context, duration)` que respeta `disableAnimationsOf`).
   - **Prohibido** hardcodear colores (`Color(...)`), `fontSize`, radios o márgenes sueltos en pantallas.
2. **Reutilización obligatoria (`lib/core/presentation/`):**
   - Buscar y reutilizar **obligatoriamente** los componentes en `lib/core/presentation/` (`dialogs/`, `sheets/`, `popovers/`, `widgets/`) y `lib/core/theme/` antes de crear piezas nuevas.
   - **Modales, hojas, detalles y confirmaciones:** todo formulario, hoja o confirmación en `lib/features/` debe construirse con `showAppDialog` + `AppDialog`, `showAppBottomSheet` + `AppModalLayout`, `showAppDetailSheet` + `AppDetailLayout` o `showAppConfirmDialog`. **Prohibido** invocar `showDialog` / `showModalBottomSheet` directamente desde `lib/features/` o reconstruir manualmente headers, footers o banners de error (`errorContainer`) que ya proveen `AppDialog` y `AppModalLayout` (`errorMessage`).
   - **Notificaciones adaptativas (`NotificationUtils`):** toda notificación de éxito, error, información o advertencia en `lib/features/` debe emitirse mediante `context.showNotificationSuccess` / `showNotificationError` / `showNotificationInfo` / `showNotificationWarning` (`lib/core/utils/extensions/notification_utils.dart`), que renderiza con `toastification` sobre el `Overlay` raíz siempre **debajo del `AppBar` o `AppPageHeader`** (banner compacto arriba al centro en móvil/`isShort` y toast arriba a la derecha en tablet, escritorio y monitor, independiente del teclado, `NavigationBar`, `FAB` y `Scaffold` anidados). **Prohibido** invocar `ScaffoldMessenger.of(context).showSnackBar` directamente desde `lib/features/`.
   - **Catálogo oficial del core:** `AppDialog`, `AppModalLayout`, `showAppDialog`, `showAppBottomSheet`, `showAppDetailSheet`, `AppDetailLayout`, `showAppConfirmDialog`, `NotificationUtils`, `AdaptiveFilterAnchor`, `AppFilterPanelFrame`, `AppFilterSegmentedBar`, `AppFilterCheckRow`, `AppFilterAccordionSection`, `AppDateFilterSection`, `AppPeriodFilterSection`, `AppActionPopover`, `AppPageHeader`, `AppListToolbar`, `AppActiveFilterChip`, `AppDataListCard`, `AppDataTableCard`, `AppDesktopSidebar`, `MobileShellDrawer`, `AppPressable`, `ServicePointSwitcherPill`, `SmartSearchBar`, `SmartDropdownField`, `MexicoTimezoneDropdown`, `StokoLogo`, `GenericEmptyState`, `CardGrid`, `ContentBounds` y `AppSpeedDialFab`.
3. **Alcance del Punto de Servicio (Global vs. Local):**
   - El **Punto de Servicio global** de toda la aplicación **solo** puede cambiarse desde **Configuración › Puntos de servicio** (`ServicePointsCubit.selectActivePoint`).
   - En **Inventario (Existencias)**, **Gastos** y **Reportes**, la pastilla `ServicePointSwitcherPill` en `AppPageHeader` opera **estrictamente en ámbito local** (estado `_localPointId` de esa vista): cambiar el punto ahí **nunca** debe modificar `ServicePointsCubit` ni propagarse a Ventas, a otras vistas ni a Configuración.
   - En vistas que leen cubits compartidos (`InventoryCubit`, `ReportsCubit`, `ExpensesCubit`), validar `state.servicePointId == activePoint.id` antes de renderizar datos para evitar fugas visuales entre puntos.
4. **Diseño orientado a operación rápida y responsive (mobile-first):**
   - **Breakpoints (`lib/core/utils/responsive.dart`):** `mobile` (`< 600 dp`), `tabletSmall` (`600–839 dp`), `tablet` (`840–1199 dp`), `desktop` (`1200–1599 dp`), `monitor` (`>= 1600 dp`). `context.isCompact` abarca `mobile || tabletSmall || isShort` (`< 840 dp` o altura `< 480 dp`).
   - **Orientación móvil (`lib/main.dart`):** teléfonos (`shortestSide < 600 dp` en Android/iOS) fijan orientación vertical (`portraitUp`/`portraitDown`); tablets (`>= 600 dp`) mantienen rotación libre.
   - **Navegación principal:** sidebar unificado (`AppDesktopSidebar`) fijo en escritorio/tablet (`>= 840 dp`) y montado en `Drawer` (`MobileShellDrawer`) en modo compacto (`context.isCompact`), más `NavigationBar` inferior para sub-secciones móviles de Inventario, Gastos y Reportes. **Configuración** usa un shell dedicado a pantalla completa (`SettingsDesktopSidebar` en escritorio/tablet y navegación apilada con `PopScope` en móvil).
   - **Cabecera y barra de lista:** `AppPageHeader` limpia con `ServicePointSwitcherPill` solo en vistas con selector local explícito (`onServicePointSelected`); `AppListToolbar` muestra búsqueda + `AdaptiveFilterAnchor` en `< 600 dp`, y tira horizontal de `AppActiveFilterChip` (con botón «Limpiar» cuando hay 2+) a la izquierda + búsqueda fija y filtros a la derecha en `>= 600 dp`.
   - **Punto de venta (`SalesView`):** catálogo en tarjetas únicas por producto (con respaldo General automático y selector adaptativo de variantes/atributos opcionales) + carrito en panel lateral en `!context.isCompact` o barra resumen + bottom sheet en `context.isCompact`.
   - **Tablas en escritorio vs. Cards en móvil:** en `!context.isCompact` usar `AppDataTableCard` en **Existencias**, **Productos**, **Presentaciones**, **Variantes**, **Categorías**, **Gastos**, **Categorías de gastos**, **Personal** y **Reportes** (`Corte`, `Historial de ventas`, `Bitácora`, `Consumos`); en `context.isCompact` usar tarjetas compactas (`CardGrid` / `AppDataListCard`).
   - **Vistas de detalle:** usar `showAppDetailSheet` + `AppDetailLayout` (panel lateral derecho en escritorio/tablet y vista de pantalla completa con `AppBar` en móvil). Al editar desde el detalle, cerrar primero el detalle antes de abrir el diálogo de edición.
   - **Confirmaciones obligatorias:** toda acción sensible de estado o eliminación (activar/desactivar en Productos, Presentaciones, Variantes, Categorías, Categorías de gastos o Personal; eliminar gastos; cerrar sesión de trabajo o punto de servicio) debe confirmarse con `showAppConfirmDialog` tanto en móvil como en escritorio.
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

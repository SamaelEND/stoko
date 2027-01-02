# ARCHITECTURE.md — Stoko (Clean Architecture + DDD)

## 1. Principios Arquitectónicos

Stoko implementa **Clean Architecture** combinada con **Domain-Driven Design (DDD)** táctico, organizada por *features* y 100% **offline-first** sobre SQLite (sin red, API ni autenticación). La dirección de dependencias es estrictamente hacia adentro (el dominio no conoce Flutter, Material, Drift ni SQLite).

### Flujo Estricto de Datos

Toda operación de lectura o escritura debe respetar exactamente esta cadena:

```text
[ Presentation ]          [ Domain ]                        [ Data ]
View (Widget)  ──►  BLoC / Cubit  ──►  UseCase  ──►  Repository (Impl)  ──►  Drift DAO  ──►  SQLite
     ▲                   │                │                  │                  │
     └──── State ────────┘                ▼                  ▼                  ▼
       (Entities)                 Repository (Interface)   Mapper         Params / Companion
```

* **View $\rightarrow$ BLoC/Cubit:** La vista solo despacha eventos/métodos y renderiza estados inmutables. Cero lógica de negocio en widgets.
* **BLoC/Cubit $\rightarrow$ UseCase:** Cada acción de negocio tiene un caso de uso dedicado (ej. `RegisterMovementUseCase`).
* **UseCase $\rightarrow$ Repository:** El caso de uso recibe un objeto de parámetros del dominio (`Params`), valida invariantes y llama al contrato abstracto del repositorio.
* **Repository $\rightarrow$ DAO:** La implementación del repositorio convierte los parámetros del dominio a **objetos de parámetros del DAO / Drift Companions** (`*DaoParams`) y llama al DAO.
* **Retorno obligatorio en Entities:** El DAO devuelve filas/modelos de Drift (`*Data`); el repositorio **siempre mapea y retorna `Entities` puras del dominio** (nunca clases generadas por Drift hacia capas superiores).

---

## 2. Estrategia de Precisión: `Decimal` en Flutter vs `int` en SQLite

Para evitar errores de punto flotante (`0.1 + 0.2 = 0.30000000000000004`) al manejar kilos de tortilla, piezas o dinero, se aplica **escala fija entera en base de datos** y **`Decimal` en Dart/Dominio**:

| Concepto | En Dominio / UI (Dart) | En Base de Datos (SQLite / Drift) | Factor de Escala | Ejemplo |
| :--- | :--- | :--- | :---: | :--- |
| **Cantidades** (`stock`, `quantity`) | Value Object `Quantity` (envuelve `Decimal`, escala 3) | `IntColumn` (`*_thousandths`) | $\times 1000$ | `2.5 kg` $\leftrightarrow$ `2500` / `1 pza` $\leftrightarrow$ `1000` |
| **Dinero** (`totalCost`, `salePrice`) | Value Object `Money` (envuelve `Decimal`, escala 2) | `IntColumn` (`*_cents`) | $\times 100$ | `\$150.50` $\leftrightarrow$ `15050` |

### Cómo distribuirlo limpiamente

1. **Capa Core / Value Objects (`lib/core/value_objects/`):**
   * `Quantity` encapsula `Decimal` (escala 3) y expone helpers seguros (`operator +`, `operator -`, `compareTo`, `isNegative`, `isZero`, `isPositive`, `format(allowDecimals: bool)`).
   * `Money` encapsula `Decimal` (escala 2) y asegura redondeo a 2 decimales (`format()`).
2. **Capa Data / Converters (`lib/core/database/converters/`):**
   * Utilidades puras con aritmética exacta (`Decimal.shift` + `BigInt`, sin `double`):
     * `QuantityMapper`: `toThousandths(Quantity) -> int` y `fromThousandths(int) -> Quantity`.
     * `MoneyMapper`: `toCents(Money) -> int` y `fromCents(int) -> Money`.
3. **Ventaja clave:** SQLite ejecuta `SUM(quantity_thousandths)` y `SUM(total_cost_cents)` directamente en queries SQL del **Cuadrante de Cuadre** con exactitud matemática absoluta, y el repositorio convierte el entero resultante a `Quantity`/`Money` al construir la `Entity`.

---

## 3. Estructura de Carpetas

Todos los nombres de carpetas, archivos, clases, tablas y columnas se mantienen en **inglés**; la interfaz de usuario y los comentarios en **español**.

```text
lib/
├── main.dart
├── core/
│   ├── database/
│   │   ├── app_database.dart             # Definición Drift + PRAGMA foreign_keys + checkpointWal()
│   │   ├── converters/
│   │   │   ├── quantity_mapper.dart      # Quantity <-> int (thousandths)
│   │   │   └── money_mapper.dart         # Money <-> int (cents)
│   │   ├── tables/                       # 18 tablas Drift (@DataClassName('*Data'))
│   │   │   ├── categories_table.dart
│   │   │   ├── products_table.dart
│   │   │   ├── packages_table.dart
│   │   │   ├── product_packages_table.dart
│   │   │   ├── variant_attributes_table.dart
│   │   │   ├── variant_attribute_values_table.dart
│   │   │   ├── product_variants_table.dart
│   │   │   ├── product_variant_values_table.dart
│   │   │   ├── product_optional_attributes_table.dart
│   │   │   ├── people_table.dart
│   │   │   ├── service_points_table.dart
│   │   │   ├── work_sessions_table.dart
│   │   │   ├── work_shifts_table.dart
│   │   │   ├── point_stocks_table.dart
│   │   │   ├── movements_table.dart
│   │   │   ├── reconciliation_snapshots_table.dart
│   │   │   ├── expense_categories_table.dart
│   │   │   └── expenses_table.dart
│   │   └── daos/                         # DAOs con métodos tipados por *DaoParams
│   │       ├── catalogs_dao.dart
│   │       ├── variants_dao.dart
│   │       ├── variants_dao_params.dart
│   │       ├── service_points_dao.dart
│   │       ├── work_sessions_dao.dart
│   │       ├── movements_dao.dart
│   │       ├── movements_dao_consolidation.dart
│   │       ├── movements_dao_params.dart
│   │       ├── reports_dao.dart
│   │       ├── expenses_dao.dart
│   │       └── expenses_dao_params.dart
│   ├── di/
│   │   ├── injection.dart                # Registro de dependencias con get_it (`getIt`)
│   │   └── catalog_dependencies.dart     # Registro modular de catálogos e inventario
│   ├── error/
│   │   ├── failures.dart                 # Jerarquía Failure (Validation, Database, NotFound, Unexpected)
│   │   └── result.dart                   # Sealed Result<T> (Success / FailureResult)
│   ├── presentation/                     # Componentes UI reutilizables del sistema de diseño
│   │   ├── dialogs/                      # AppDialog, AppConfirmDialog
│   │   ├── popovers/                     # AdaptiveFilterAnchor, AppDateFilterSection, AppPeriodFilterSection, AppFilterPanel*, AppActionPopover
│   │   ├── sheets/                       # AppBottomSheet (AppModalLayout), AppDetailSheet (AppDetailLayout)
│   │   └── widgets/                      # AppPageHeader, AppListToolbar, AppDataTableCard, AppDataListCard, AppDesktopSidebar, MobileShellDrawer, AppPressable, SmartSearchBar, SmartDropdownField, ServicePointSwitcherPill, GenericEmptyState, CardGrid, ContentBounds, AppSpeedDialFab, StokoLogo
│   ├── router/                           # Navegación declarativa con go_router (ShellRoute)
│   │   ├── app_navigation_routes.dart
│   │   └── app_router.dart
│   ├── theme/                            # Paleta, tipografía, movimiento y Material 3
│   │   ├── app_palette.dart              # Verde Pavo + Azul Marino sobre Papel Frío (Light) y Marino Grafito (Dark)
│   │   ├── app_tokens.dart               # AppInsets, AppRadii, AppLayout
│   │   ├── app_text_theme.dart           # Escala tipográfica Roboto Material 3
│   │   ├── app_motion.dart               # Duraciones, curvas y helper accesible motion()
│   │   ├── app_custom_colors.dart        # ThemeExtension para feedback y estados
│   │   ├── app_theme.dart                # lightTheme y darkTheme Material 3 (botones StadiumBorder)
│   │   └── theme_controller.dart         # Persistencia y cambio de tema claro/oscuro
│   ├── utils/
│   │   ├── extensions/
│   │   │   └── notification_utils.dart   # Notificaciones adaptativas con toastification sobre Overlay raíz
│   │   ├── day_filter.dart               # Filtro inmutable de un solo día con zona horaria del punto
│   │   ├── period_filter.dart            # Filtro de período (hoy/semana/mes/año/rango) en zona del punto
│   │   ├── formatters.dart               # Formateo de fechas (dd/mmm/yyyy), cantidades y montos (intl)
│   │   ├── responsive.dart               # ScreenClass (mobile/tabletSmall/tablet/desktop/monitor) e isCompact
│   │   ├── text_normalizer.dart          # Normalización Title Case en español
│   │   ├── timezone_controller.dart      # Zonas horarias IANA de México 100% offline
│   │   └── uuid_v7.dart                  # Generador UUID v7 (RFC 9562) monotónico offline
│   └── value_objects/
│       ├── quantity.dart                 # Envuelve Decimal (escala 3)
│       └── money.dart                    # Envuelve Decimal (escala 2)
└── features/
    ├── sales/                            # Ventas del turno activo, carrito, cobro y turnos
    ├── inventory/                        # Existencias, Productos, Presentaciones, Variantes y Categorías
    │   ├── domain/
    │   │   ├── entities/
    │   │   ├── repositories/
    │   │   ├── usecases/
    │   │   └── utils/
    │   ├── data/
    │   │   ├── models/                   # Mappers Drift Row <-> Entity y *DaoParams
    │   │   └── repositories/
    │   └── presentation/
    │       ├── cubit/
    │       ├── views/                    # Pantallas adaptativas
    │       └── widgets/                  # Compartidos en raíz + subcarpetas por sub-módulo
    ├── people/                           # Gestión de personal y clientes frecuentes
    ├── service_points/                   # Creación, edición de nombre, cierre, arrastre y sesiones
    ├── expenses/                         # Gastos operativos: historial por período, resumen y categorías
    ├── reports/                          # Corte, Historial de ventas, Bitácora, Consumos, CSV y PDF
    ├── settings/                         # Configuración (Apariencia, Puntos de servicio, Respaldo)
    └── backup/                           # Backup/Restore .db con selector de carpeta
```

---

## 4. Esquema de Tablas en Drift (SQLite)

Todas las 18 tablas usan **`id: TextColumn` con UUID versión 7 (`UuidV7.generate`, RFC 9562)** como clave primaria ordenable cronológicamente (`primaryKey => {id}`) y claves foráneas `TextColumn`, acompañadas de índices dedicados en FKs y columnas de búsqueda local para consultas rápidas sin conexión.

### `categories` (`@DataClassName('CategoryData')`)

* `id`: `TextColumn` (PK, UUID v7 via `UuidV7.generate`)
* `code`: `TextColumn` (unique, obligatorio en mayúsculas; autogenerado `<PREFIJO>-NNN` si el usuario no lo captura)
* `name`: `TextColumn` (unique)
* `description`: `TextColumn` (nullable, máximo 120 caracteres; guía breve de los productos de la categoría)
* `isActive`: `BoolColumn` (default `true`)
* `isSystem`: `BoolColumn` (default `false`; registros semilla del sistema no se pueden editar, solo desactivar)
* *Índice:* `(isActive, name)`.
* *Semilla:* `General` (`GEN-001`, `isSystem: true`).

### `products` (`@DataClassName('ProductData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `categoryId`: `TextColumn` (FK $\rightarrow$ `categories.id`)
* `sku`: `TextColumn` (unique, en mayúsculas; autogenerado editable)
* `name`: `TextColumn` (normalizado en Title Case)
* `baseUnit`: `TextColumn` (ej. `'pza'`, `'kg'`, `'lt'`, `'paq'`)
* `allowDecimals`: `BoolColumn` (default `false`)
* `salePriceCents`: `IntColumn` (nullable, precio de venta por unidad base en centavos $\times 100$; se edita en acción independiente)
* `trackStockByVariant`: `BoolColumn` (default `false`; habilita control de existencias independiente por variante)
* `isActive`: `BoolColumn` (default `true`)
* *Índices:* `(categoryId)`, `(isActive, name)`.

### `packages` (`@DataClassName('PackageData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `name`: `TextColumn` (unique, normalizado en Title Case; ej. `'Caja'`, `'Paquete'`, `'Docena'`)
* `description`: `TextColumn` (nullable, máximo 120 caracteres)
* `isActive`: `BoolColumn` (default `true`)
* `isSystem`: `BoolColumn` (default `false`)
* *Índice:* `(isActive, name)`.
* *Semilla:* `Caja` (`isSystem: true`).

### `product_packages` (`@DataClassName('ProductPackageData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `productId`: `TextColumn` (FK $\rightarrow$ `products.id`, `ON DELETE CASCADE`)
* `packageId`: `TextColumn` (FK $\rightarrow$ `packages.id`, `ON DELETE RESTRICT`)
* `quantityPerPackageThousandths`: `IntColumn` (escala $\times 1000$, equivalencia propia del producto; ej. `24000`, `12000`, `8000`)
* *Índices:* `(productId)`, `(packageId)`.
* *Unicidad compuesta:* `(productId, packageId, quantityPerPackageThousandths)` (permite asignar múltiples equivalencias de una misma presentación al mismo producto, ej. Caja de 12 y Caja de 24).

### `variant_attributes` (`@DataClassName('VariantAttributeData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `name`: `TextColumn` (unique, normalizado en Title Case; ej. `'Tipo'`, `'Color'`, `'Talla'`)
* `description`: `TextColumn` (nullable, máximo 120 caracteres)
* `isActive`: `BoolColumn` (default `true`)
* `isSystem`: `BoolColumn` (default `false`)
* *Índice:* `(isActive, name)`.
* *Semilla:* `Tipo` (`isSystem: true`).

### `variant_attribute_values` (`@DataClassName('VariantAttributeValueData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `attributeId`: `TextColumn` (FK $\rightarrow$ `variant_attributes.id`, `ON DELETE CASCADE`)
* `name`: `TextColumn` (normalizado en Title Case; único por atributo)
* `isActive`: `BoolColumn` (default `true`)
* `isSystem`: `BoolColumn` (default `false`)
* *Índice:* `(attributeId, isActive)`. *Unicidad compuesta:* `(attributeId, name)`.
* *Semilla:* `Estándar` en `Tipo` (`isSystem: true`). Al renombrar un valor del usuario (`isSystem == false`), se propagan las etiquetas en `product_variants.label` dentro de transacción sin alterar `movements.variant_label` por auditoría.

### `product_variants` (`@DataClassName('ProductVariantData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `productId`: `TextColumn` (FK $\rightarrow$ `products.id`, `ON DELETE CASCADE`)
* `sku`: `TextColumn` (unique)
* `label`: `TextColumn` (etiqueta compuesta de la variante)
* `salePriceCents`: `IntColumn` (nullable; precio propio opcional de la variante)
* `isActive`: `BoolColumn` (default `true`)
* *Índice:* `(productId)`.

### `product_variant_values` (`@DataClassName('ProductVariantValueData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `productVariantId`: `TextColumn` (FK $\rightarrow$ `product_variants.id`, `ON DELETE CASCADE`)
* `attributeValueId`: `TextColumn` (FK $\rightarrow$ `variant_attribute_values.id`, `ON DELETE RESTRICT`)
* *Índice:* `(attributeValueId)`. *Unicidad compuesta:* `(productVariantId, attributeValueId)`.

### `product_optional_attributes` (`@DataClassName('ProductOptionalAttributeData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `productId`: `TextColumn` (FK $\rightarrow$ `products.id`, `ON DELETE CASCADE`)
* `attributeId`: `TextColumn` (FK $\rightarrow$ `variant_attributes.id`, `ON DELETE CASCADE`)
* *Índice:* `(productId)`. *Unicidad compuesta:* `(productId, attributeId)` (atributos informativos seleccionados en venta sin generar stock independiente).

### `people` (`@DataClassName('PersonData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `name`: `TextColumn` (unique, normalizado en Title Case)
* `alias`: `TextColumn` (nullable, opcional, normalizado en Title Case)
* `canAttend`: `BoolColumn` (default `true`; habilita a la persona para iniciar y relevar turnos sin afectar el cliente de ventas)
* `isActive`: `BoolColumn` (default `true`)
* *Índice:* `(isActive, name)`.

### `service_points` (`@DataClassName('ServicePointData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `name`: `TextColumn` (normalizado en Title Case)
* `startDate`: `DateTimeColumn`
* `endDate`: `DateTimeColumn` (nullable)
* `status`: `TextColumn` (`'ACTIVE'` | `'CLOSED'`)
* `timezone`: `TextColumn` (IANA, default `'America/Merida'`)
* `originPointId`: `TextColumn` (nullable, FK $\rightarrow$ `service_points.id`)
* *Índice:* `(status, startDate)`.

### `work_sessions` (`@DataClassName('WorkSessionData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `servicePointId`: `TextColumn` (FK $\rightarrow$ `service_points.id`, `ON DELETE CASCADE`)
* `description`: `TextColumn` (nullable, descripción opcional de la jornada)
* `openedAt`: `DateTimeColumn` (define la fecha operativa de todos los movimientos de la sesión)
* `closedAt`: `DateTimeColumn` (nullable; `null` indica sesión abierta)
* *Índice:* `(servicePointId, closedAt)`.

### `work_shifts` (`@DataClassName('WorkShiftData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `sessionId`: `TextColumn` (FK $\rightarrow$ `work_sessions.id`, `ON DELETE CASCADE`)
* `personId`: `TextColumn` (nullable, FK $\rightarrow$ `people.id`, `ON DELETE SET NULL`; responsable que atiende el turno)
* `label`: `TextColumn` (nullable, etiqueta opcional ej. `'Mañana'`, `'Tarde'`)
* `openedAt`: `DateTimeColumn`
* `closedAt`: `DateTimeColumn` (nullable; `null` indica turno activo)
* *Índices:* `(sessionId, closedAt)`, `(personId)`.

### `point_stocks` (`@DataClassName('PointStockData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `servicePointId`: `TextColumn` (FK $\rightarrow$ `service_points.id`)
* `productId`: `TextColumn` (FK $\rightarrow$ `products.id`)
* `variantId`: `TextColumn` (nullable, FK $\rightarrow$ `product_variants.id`, `ON DELETE CASCADE`)
* `warehouseStockThousandths`: `IntColumn` (default `0`)
* `salesStockThousandths`: `IntColumn` (default `0`)
* *Índice:* `(servicePointId, productId)`.
* *Índices únicos parciales:* `(servicePointId, productId) WHERE variant_id IS NULL` y `(servicePointId, productId, variantId) WHERE variant_id IS NOT NULL`.

### `movements` (`@DataClassName('MovementData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `servicePointId`: `TextColumn` (FK $\rightarrow$ `service_points.id`)
* `productId`: `TextColumn` (FK $\rightarrow$ `products.id`)
* `variantId`: `TextColumn` (nullable, FK $\rightarrow$ `product_variants.id`, `ON DELETE SET NULL`)
* `variantLabel`: `TextColumn` (nullable; fotografía histórica inmutable de la variante en el momento del movimiento)
* `personId`: `TextColumn` (nullable, FK $\rightarrow$ `people.id`)
* `sessionId`: `TextColumn` (nullable, FK $\rightarrow$ `work_sessions.id`, `ON DELETE SET NULL`)
* `shiftId`: `TextColumn` (nullable, FK $\rightarrow$ `work_shifts.id`, `ON DELETE SET NULL`)
* `type`: `TextColumn` (`INITIAL_INVENTORY`, `PURCHASE`, `TRANSFER_TO_SALES`, `RETURN_TO_WAREHOUSE`, `SALE`, `CUSTOMER_RETURN`, `INTERNAL_USE`, `WASTE`, `ADJUSTMENT`)
* `zone`: `TextColumn` (`'WAREHOUSE'` | `'SALES'`)
* `quantityThousandths`: `IntColumn` (siempre positivo)
* `isPositive`: `BoolColumn` (default `true`; define signo en `ADJUSTMENT`)
* `totalCostCents`: `IntColumn` (nullable; costo de compra o monto de venta/devolución)
* `note`: `TextColumn` (nullable)
* `createdAt`: `DateTimeColumn`
* *Índices:* `(servicePointId, createdAt)`, `(servicePointId, sessionId)`, `(servicePointId, productId)`, `(servicePointId, personId)`, `(sessionId, shiftId)`, `(variantId)`.

### `reconciliation_snapshots` (`@DataClassName('ReconciliationSnapshotData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `servicePointId`: `TextColumn` (FK $\rightarrow$ `service_points.id`)
* `categoryId`: `TextColumn` (nullable, FK $\rightarrow$ `categories.id`)
* `productId`: `TextColumn` (nullable, FK $\rightarrow$ `products.id`)
* `variantId`: `TextColumn` (nullable, FK $\rightarrow$ `product_variants.id`, `ON DELETE SET NULL`)
* `countTarget`: `TextColumn` (default `'TOTAL'`; alcance del conteo: `'TOTAL'` | `'WAREHOUSE'` | `'SALES'`)
* `scopeLabel`: `TextColumn` (nombre del producto o categoría del corte)
* `baseUnit`: `TextColumn` (`'pza'`, `'kg'`, `'lt'`, etc.)
* `allowDecimals`: `BoolColumn` (default `false`)
* `entriesThousandths`, `salesThousandths`, `otherOutThousandths`: `IntColumn` (escala $\times 1000$)
* `expectedWarehouseThousandths`, `expectedSalesThousandths`, `manualCountThousandths`, `differenceThousandths`: `IntColumn` (escala $\times 1000$)
* `note`: `TextColumn` (nullable)
* `createdAt`: `DateTimeColumn`
* *Índices:* `(servicePointId, createdAt)`, `(servicePointId, productId)`.

### `expense_categories` (`@DataClassName('ExpenseCategoryData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `code`: `TextColumn` (unique, mayúsculas; autogenerado `<PREFIJO>-NNN` si no se captura)
* `name`: `TextColumn` (unique, normalizado en Title Case)
* `description`: `TextColumn` (nullable, máximo 120 caracteres; guía breve de qué gastos incluye la categoría)
* `isActive`: `BoolColumn` (default `true`)
* `isSystem`: `BoolColumn` (default `false`)
* `createdAt`: `DateTimeColumn`
* *Índice:* `(isActive, name)`.
* *Semilla:* `Servicios` (`SER-001`, `isSystem: true`).

### `expenses` (`@DataClassName('ExpenseData')`)

* `id`: `TextColumn` (PK, UUID v7)
* `concept`: `TextColumn`
* `amountCents`: `IntColumn` (monto en centavos, escala $\times 100$)
* `categoryId`: `TextColumn` (FK $\rightarrow$ `expense_categories.id`)
* `servicePointId`: `TextColumn` (FK $\rightarrow$ `service_points.id`)
* `personId`: `TextColumn` (nullable, FK $\rightarrow$ `people.id`; persona a quien se atribuye el gasto)
* `registeredByPersonId`: `TextColumn` (nullable, FK $\rightarrow$ `people.id`; persona que registró el gasto)
* `sessionId`: `TextColumn` (nullable, FK $\rightarrow$ `work_sessions.id`, `ON DELETE SET NULL`; se asocia automáticamente a la sesión abierta del punto)
* `note`: `TextColumn` (nullable)
* `createdAt`: `DateTimeColumn`
* *Índices:* `(servicePointId, createdAt)`, `(servicePointId, categoryId)`, `(servicePointId, sessionId)`, `(servicePointId, personId)`.

---

## 5. Dependencias (`pubspec.yaml`)

### Dependencias de Producción (`dependencies`)

| Paquete | Propósito |
| :--- | :--- |
| `material_ui` | Paquete oficial Material 3 generado por Flutter 3.50.1. |
| `flutter_bloc` | Manejo de estado predecible mediante Cubits/BLoCs. |
| `equatable` | Comparación por valor en Entities, Value Objects y States. |
| `get_it` | Inyección de dependencias en `lib/core/di/injection.dart`. |
| `go_router` | Navegación declarativa con `ShellRoute` y shell adaptable. |
| `shared_preferences` | Preferencias locales ligeras (punto activo seleccionado, tema, etc.). |
| `decimal` | Aritmética decimal exacta en capa de Dominio y Presentación. |
| `drift` | ORM reactivo y tipado sobre SQLite con DAOs y transacciones atómicas. |
| `sqlite3_flutter_libs` | Soporte de binarios SQLite para plataformas móviles. |
| `path_provider` | Obtención de rutas internas seguras para la base de datos. |
| `path` | Construcción segura de rutas de archivos. |
| `file_picker` | Selector nativo de carpetas/archivos para exportar y restaurar respaldos `.db`. |
| `csv` | Generación de archivos CSV (con BOM UTF-8) de Historial de ventas, Bitácora, Cortes y Consumos. |
| `pdf` | Generación 100% offline de reportes PDF agrupados por sesión (Historial de ventas y Bitácora), Cortes y Consumos. |
| `intl` | Formateo de fechas, horas y moneda local. |
| `timezone` | Conversión 100% offline de fechas UTC a zonas horarias IANA de México por punto de servicio. |
| `toastification` | Notificaciones adaptativas (`NotificationUtils`) sobre el `Overlay` raíz en todas las plataformas. |

### Dependencias de Desarrollo (`dev_dependencies`)

| Paquete | Propósito |
| :--- | :--- |
| `drift_dev` | Generación de código para tablas, DAOs y `AppDatabase`. |
| `build_runner` | Ejecución de generadores de código. |
| `bloc_test` | Pruebas unitarias de Cubits/BLoCs. |
| `mocktail` | Mocks limpios sin generación de código para tests de UseCases y Repositorios. |

---

## 6. Convenciones Clave

1. **Inmutabilidad y `Result<T>`:** Todas las `Entities`, `ValueObjects`, `Params` y `States` son `final` e inmutables (`Equatable`). Las operaciones falibles entre capas usan `Result<T>` (`Success` / `FailureResult`) con `Failure` tipados.
2. **Transacciones atómicas:** Toda escritura que altere `point_stocks` y `movements` se ejecuta dentro de `db.transaction(() async { ... })` en el DAO correspondiente.
3. **Cero fuga de capas:** Nunca importar `package:drift/drift.dart` dentro de `domain/` ni `presentation/`, ni `material` dentro de `domain/`.
4. **Semillas protegidas (`isSystem: true`):** Los registros base del sistema (`General`, `Servicios`, `Caja`, `Tipo` / `Estándar`) son inmutables en contenido; solo se permite cambiar su estado `isActive`.
5. **Respaldo seguro:** Antes de exportar el archivo `.db`, ejecutar `await checkpointWal()` (`PRAGMA wal_checkpoint(TRUNCATE);`). Al restaurar, validar cabecera SQLite, `PRAGMA integrity_check`, `PRAGMA user_version == 1` y las 18 tablas del esquema.
6. **Sistema visual y diseño responsive:**
   - Paleta **Verde Pavo + Azul Marino** sobre **Papel Frío** (Light) y **Marino Grafito** (Dark), botones M3 con `StadiumBorder`, tipografía `AppTextTheme` (Roboto) y transiciones accesibles via `AppMotion` (`motion()`).
   - Breakpoints `ScreenClass`: `mobile` (`< 600 dp`), `tabletSmall` (`600–839 dp`), `tablet` (`840–1199 dp`), `desktop` (`1200–1599 dp`), `monitor` (`>= 1600 dp`), con `isCompact = mobile || tabletSmall || isShort`. Teléfonos (`shortestSide < 600 dp`) bloquean orientación vertical.
   - Toda pantalla consume `lib/core/theme/` y `lib/core/presentation/` siguiendo `AGENTS.md`, `flutter-ui-estandar` y `flutter-responsive`.

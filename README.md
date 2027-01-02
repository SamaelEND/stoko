<p align="center">
  <img src="stoko_logo.svg" alt="Logo de Stoko" width="112" />
</p>

<h1 align="center">Stoko</h1>

<p align="center">
  <strong>Control de inventarios, gastos operativos y reportes por punto de servicio, 100 % offline-first.</strong><br/>
  Pensado como una libreta operativa de inventario, movimientos, gastos y cuadre — con registro ágil de ventas con carrito, sin la complejidad de un ERP o caja fiscal.
</p>

---

## Propósito

**Stoko** nace para operadores que necesitan llevar el control rápido y exacto de su mercancía y gastos en distintos lugares, eventos o jornadas (**Puntos de Servicio**): qué entra a **Bodega**, qué se surte a **Venta**, cuánto se vende, cuánto se consume internamente, se merma o se gasta en operación, y comprobar al cierre que las cuentas cuadren.

Aunque incluye una vista ágil de **Ventas con catálogo en tarjetas y carrito** (para descontar existencias y llevar su historial), **Stoko no es un sistema de facturación ni contabilidad**: su foco principal es la **trazabilidad del inventario**, el **control operativo diario** y los **reportes de cuadre**.

### Qué contempla y qué queda fuera de alcance

| Incluido en Stoko | Fuera de alcance (por diseño) |
| :--- | :--- |
| Operación 100 % local y sin internet (SQLite) | Servidores, nube, APIs o sincronización remota |
| Operador único sin fricción | Login, contraseñas, PINs o gestión de roles |
| Ventas ágiles con carrito, variantes, devoluciones de cliente y gastos operativos | Facturación, impuestos, descuentos, tickets fiscales o caja compleja |
| Control exacto de cantidades (enteras o decimales), presentaciones múltiples y variantes | Cuentas por cobrar/pagar o contabilidad financiera |

---

## Cómo funciona

Stoko se organiza alrededor de cuatro ideas simples:

1. **Catálogo global reutilizable con semillas listas para operar:** das de alta tus categorías, productos (con unidad base, precio de venta opcional, decimales, **múltiples presentaciones** y **variantes**), categorías de gastos y personal una sola vez (normalizados automáticamente a *Title Case*), y los usas en todos tus puntos de servicio. Incluye registros semilla protegidos (`General`, `Servicios`, `Caja`, `Tipo` / `Estándar`) para empezar de inmediato.
2. **Puntos de servicio con continuidad, sesiones y turnos:** cada jornada, sede o evento es un punto independiente (`Activo` o `Cerrado`) con su propia zona horaria y sesiones de trabajo (agrupadas por su fecha de apertura para jornadas que cruzan medianoche). Dentro de una misma sesión puedes registrar varios **turnos (relevos)** eligiendo quién atiende. Al abrir un punto nuevo puedes:
   - **Empezar en cero** (`Bodega = 0`, `Venta = 0`).
   - **Traer sobrante y pasar todo a Bodega** (suma `Bodega + Venta` del punto origen y lo carga en Bodega).
   - **Traer sobrante tal como quedó** (conserva exactamente Bodega y Venta).
   - En los modos con arrastre puedes **desmarcar los productos** que no quieras trasladar al siguiente punto.
3. **Dos zonas y trazabilidad inmutable:** el stock nunca se edita «a mano». Toda variación ocurre dentro de una transacción atómica que registra un movimiento entre **Bodega** y **Venta**:
   - `Inventario inicial`, `Compra` (costo opcional), `Traspaso a Venta` (surtir), `Devolución a Bodega`, `Venta`, `Devolución de cliente` (a stock o a merma), `Uso interno` (`Operación` o asignado a `Personal`), `Merma` y `Ajuste` manual.
4. **Cuadre y reportes verificables:** al cierre puedes comparar el inventario esperado contra tu conteo real usando la fórmula:

$$\text{Inicial} + \text{Compras} \pm \text{Ajustes} - \text{Ventas netas} - \text{Uso interno} - \text{Mermas} = \text{Saldo final (Bodega + Venta)}$$

---

## Qué tiene implementado actualmente

### Operación diaria
- **Ventas (sesión, turnos y carrito):**
  - Al iniciar sesión se selecciona obligatoriamente quién atiende el primer turno (si aún no hay personal habilitado, se guía directo a **Personal**), y durante la jornada puedes registrar relevos con **Cambiar turno** sin cerrar la sesión del día.
  - **Catálogo en tarjetas únicas por producto** con respaldo General automático, **selector adaptativo de variantes y atributos opcionales**, y **carrito de venta** (panel lateral en escritorio/tablet; barra resumen y hoja inferior en móvil) con cliente **Cliente general** por defecto — independiente de quién atiende el turno — y precio editable por línea.
  - Operaciones rápidas de **Devolución de cliente** (`Regresar a stock` o `Mandar a merma` en una sola transacción atómica), **Uso interno** (`Operación` vs. `Personal` con búsqueda por nombre/alias y atajo para crear personal) y acceso directo a **Reportes › Historial de ventas**.
- **Inventario › Existencias:** tablero por producto con saldos separados de **Bodega** y **Venta** (en unidad base, equivalencia en presentaciones y desglose por variantes con reparto general/variantes), vista de detalle y acciones rápidas de *Compra*, *Surtir*, *Devolver a Bodega*, *Uso interno*, *Merma* y *Ajuste manual*.
- **Gastos operativos:** registro y consulta de gastos por punto de servicio asociados automáticamente a la sesión abierta, con atribución opcional a personal, registro de quién capturó el gasto, resumen con desglose por categoría y filtros por período (`Hoy`, `Esta semana`, `Este mes`, `Este año` o rango personalizado), categoría, persona y sesión.
- **Selector local de Punto de Servicio:** en **Existencias**, **Gastos** y **Reportes** puedes cambiar temporalmente el punto consultado mediante la pastilla del encabezado sin alterar el punto global de la app (el punto global solo se cambia en **Configuración › Puntos de servicio**).

### Catálogo global
- **Inventario › Productos (`Catálogo global`):** SKU autogenerado editable, preselección de la última categoría usada, unidad base (`pza`, `kg`, `lt`, `paq`, `bolsa` u otra), soporte de decimales, **precio de venta editable en acción independiente**, asignación de **múltiples presentaciones** (incluso varias equivalencias del mismo tipo, ej. *Caja 12* y *Caja 24*) y configuración de **variantes** (con stock independiente por variante o atributos opcionales informativos).
- **Inventario › Presentaciones:** catálogo global reutilizable de empaques con descripción opcional y semilla protegida `Caja`.
- **Inventario › Variantes:** catálogo global de atributos y valores (ej. *Tipo*, *Color*, *Talla*) con semilla protegida `Tipo` → `Estándar`; al renombrar un valor del usuario se actualizan las etiquetas de variantes sin alterar el histórico de movimientos.
- **Inventario › Categorías y Gastos › Categorías:** alta, edición, código autogenerado en mayúsculas, descripción breve opcional (hasta 120 caracteres), activación/desactivación y semillas protegidas (`General`/`GEN-001` y `Servicios`/`SER-001`).
- **Personal:** catálogo ligero con nombre, alias opcional y switch **Atiende turnos** (activado por defecto) para indicar quién puede abrir o relevar turnos en Ventas, independiente del cliente en ventas.
- **Normalización automática:** nombres de categorías (de productos y gastos), productos, presentaciones, atributos/valores de variantes, personal, alias y puntos de servicio se normalizan automáticamente a *Title Case* al guardar.

### Reportes y exportación
- **Corte:** tabla comparativa de entradas, salidas, saldo esperado y guardado de cortes de auditoría por producto o por categoría (con historial de cortes).
- **Historial de ventas:** vista de solo lectura con ventas y devoluciones, **Total neto**, filtro por un solo día (`Hoy`, `Ayer`, `Elegir fecha` basado en la fecha de apertura de la sesión), filtro jerárquico **Sesión de trabajo → Turnos** (al marcar una sesión aparecen sus turnos debajo), categoría y columnas separadas (`Monto` y `Nota`).
- **Bitácora:** historial completo de movimientos con filtros por día (fecha de apertura de sesión), **Sesión de trabajo → Turnos**, tipo, categoría y persona, con columnas separadas (`Monto / Costo` y `Nota`).
- **Consumos:** consumo interno agrupado por persona y producto, filtrable por **Sesión de trabajo → Turnos**.
- **Exportación offline:** **CSV** (con BOM UTF-8 compatible con Excel y zona horaria del punto) y **PDF** (tablas separadas por sesión con subtotales en *Historial de ventas*, encabezado de alcance y tablas por sesión en *Bitácora*, más exportación de *Cortes* y *Consumos*).

### Configuración, diseño y respaldo
- **Configuración dedicada:** shell propio a pantalla completa con sidebar en escritorio/tablet y navegación apilada en móvil para **Puntos de servicio**, **Respaldo** y **Apariencia**.
- **Puntos de servicio:** creación con continuidad/arrastre selectivo, edición de nombre, selección de zona horaria de México, cambio del punto activo global y cierre de puntos (los puntos cerrados quedan en solo lectura para consulta histórica).
- **Respaldo y restauración SQLite (`.db`):** exportación ejecutando `PRAGMA wal_checkpoint(TRUNCATE)` y restauración validando cabecera SQLite, integridad (`PRAGMA integrity_check`), `PRAGMA user_version == 1` y las **18 tablas** del esquema de Stoko con rollback seguro ante errores.
- **Identidad visual, notificaciones y experiencia adaptativa:** Material 3 en temas **Claro (Papel Frío)** y **Oscuro (Marino Grafito)** con paleta **Verde Pavo + Azul Marino**, botones pill (`StadiumBorder`), notificaciones adaptativas con `toastification` sobre el `Overlay` raíz siempre debajo de la cabecera en móvil y escritorio, barra de herramientas con chips de filtros activos en escritorio/tablet, layout compacto (`< 840 dp`) con orientación vertical fija en teléfonos (`shortestSide < 600 dp`), soporte de escalado de texto hasta 200 % e íconos nativos configurados para Android, iOS, Linux, Windows, macOS y Web.

---

## Arquitectura y precisión

- **Arquitectura:** Clean Architecture + DDD por *feature* (`View → Cubit → UseCase → Repository → Drift DAO → SQLite`), con `Result<T>` tipado, inyección de dependencias vía `get_it`, estado con `flutter_bloc` y navegación con `go_router`.
- **Base de datos SQLite (Drift):** 18 tablas con claves primarias **UUID v7** (`TextColumn`, RFC 9562) ordenables cronológicamente e índices dedicados para operación rápida 100 % offline.
- **Precisión matemática sin `double`:**
  - En dominio y UI se usan Value Objects inmutables sobre `Decimal` (`Quantity` con escala 3 y `Money` con escala 2).
  - En SQLite (Drift) se almacenan enteros exactos en milésimas ($\times 1000$) para cantidades y centavos ($\times 100$) para costos, precios de venta y gastos.
- **Documentación técnica del repositorio:**
  - [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — capas, esquema Drift (18 tablas) y dependencias.
  - [AGENTS.md](AGENTS.md) — reglas de desarrollo, diseño UI y estándares del proyecto.

---

## Desarrollo, pruebas y releases

El proyecto fija la versión de Flutter mediante **FVM** (`.fvmrc`: Flutter `3.50.1`).

```bash
# Instalar dependencias
fvm flutter pub get

# Generar código de Drift (si se modifican tablas o DAOs)
fvm dart run build_runner build --delete-conflicting-outputs

# Ejecutar la aplicación
fvm flutter run

# Verificar formato, análisis estático y pruebas
fvm dart format --output=none --set-exit-if-changed lib test
fvm flutter analyze
fvm flutter test
```

Al publicar un tag `v*` (por ejemplo `v1.0.0`), GitHub Actions (`.github/workflows/release.yml`) compila y adjunta automáticamente al Release los APKs firmados de Android por arquitectura (`arm64-v8a`, `armeabi-v7a`, `x86_64`) y el paquete portable de Windows (`windows-x64.zip`).

> **Identificador de paquete:** `com.man.dev.stoko` · **Suite actual:** 334 pruebas unitarias, de DAOs en memoria, de widgets y de integración.

---

## Licencia

```text
Stoko — Control de inventarios y reportes por punto de servicio.
Copyright (C) 2026 Manuel Alvarez

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU Affero General Public License as published
by the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the
GNU Affero General Public License for more details.
```

Consulta el texto completo en [LICENSE](LICENSE).

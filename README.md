<p align="center">
  <img src="stoko_logo.svg" alt="Logo de Stoko" width="112" />
</p>

<h1 align="center">Stoko</h1>

<p align="center">
  <strong>Control de inventarios y reportes por punto de servicio, 100 % offline-first.</strong><br/>
  Pensado como una libreta operativa de inventario, movimientos y cuadre — con registro básico de ventas, sin la complejidad de un sistema de punto de venta (POS).
</p>

---

## Propósito

**Stoko** nace para operadores que necesitan llevar el control rápido y exacto de su mercancía en distintos lugares, eventos o jornadas (**Puntos de Servicio**): qué entra a **Bodega**, qué se surte a **Venta**, cuánto se vende, cuánto se consume internamente o se merma, y comprobar al cierre que las cuentas cuadren.

Aunque permite registrar **ventas de manera básica** (para descontar existencias y llevar su bitácora), **Stoko no es un sistema POS**: su foco principal es la **trazabilidad del inventario** y los **reportes de cuadre**.

### Qué contempla y qué queda fuera de alcance

| Incluido en Stoko | Fuera de alcance (por diseño) |
| :--- | :--- |
| Operación 100 % local y sin internet (SQLite) | Servidores, nube, APIs o sincronización remota |
| Operador único sin fricción | Login, contraseñas, PINs o gestión de roles |
| Registro básico de ventas (precio unitario opcional) y devoluciones de cliente | Facturación, impuestos, descuentos, tickets fiscales o caja compleja |
| Control exacto de cantidades (enteras o decimales) y empaques | Cuentas por cobrar/pagar o contabilidad financiera |

---

## Cómo funciona

Stoko se organiza alrededor de cuatro ideas simples:

1. **Catálogo global reutilizable:** das de alta tus categorías, productos (con unidad base, precio de venta opcional, decimales y presentaciones/empaques) y personal una sola vez (normalizados automáticamente a *Title Case*), y los usas en todos tus puntos de servicio.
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
- **Ventas (sesión y turno activos):**
  - Al iniciar sesión se selecciona obligatoriamente quién atiende el primer turno (si aún no hay personal habilitado, se guía directo a **Personal**), y durante la jornada puedes registrar relevos con **Cambiar turno** sin cerrar la sesión del día.
  - Enfocada en la sesión abierta con **Nueva venta** (cantidad `1` por defecto, cliente **Cliente general** por defecto — independiente de quién atiende el turno — y monto total autocalculado editable si el producto tiene precio unitario), **Devolución de cliente** (disponible en menú y FAB móvil, eligiendo `Regresar a stock` o `Mandar a merma` en una sola transacción atómica), **Uso interno** (`Operación` vs. `Personal` con búsqueda por nombre/alias y atajo para crear personal), listado ocultable/visible y acceso rápido a **Reportes › Historial de ventas**.
- **Inventario › Existencias:** tablero por producto con saldos separados de **Bodega** y **Venta** (en unidad base y equivalencia en empaques), acciones rápidas de *Compra*, *Surtir*, *Devolver a Bodega*, *Uso interno* (`Operación / Personal`), *Merma* y *Ajuste manual*.
- **Selector local de Punto de Servicio:** en **Existencias** y **Reportes** puedes cambiar temporalmente el punto consultado mediante la pastilla del encabezado sin alterar el punto global de la app (el punto global solo se cambia en **Configuración › Puntos de servicio**).

### Catálogo global
- **Inventario › Productos (`Catálogo global`):** SKU autogenerado editable, unidad base (`pza`, `kg`, `lt`, `paq`, `bolsa` u otra), **precio de venta unitario opcional**, soporte de decimales y **múltiples presentaciones/empaques** por producto (ej. *Caja 24*, *Caja 12*).
- **Inventario › Categorías:** alta, edición, código autogenerado en mayúsculas y activación/desactivación.
- **Personal:** catálogo ligero con nombre, alias opcional y switch **Atiende turnos** (activado por defecto) para indicar quién puede abrir o relevar turnos en Ventas. Esta opción no afecta a quién se le vende el producto (que por defecto sigue siendo **Cliente general**, o cualquier persona activa).
- **Normalización automática:** nombres de categorías, productos, empaques, personal, alias y puntos de servicio se normalizan automáticamente a *Title Case* al guardar.

### Reportes y exportación
- **Corte:** tabla comparativa de entradas, salidas, saldo esperado y guardado de cortes de auditoría por producto o por categoría (con historial de cortes).
- **Historial de ventas:** vista de solo lectura con ventas y devoluciones, **Total neto**, filtro por un solo día (`Hoy`, `Ayer`, `Elegir fecha` basado en la fecha de apertura de la sesión), filtro jerárquico **Sesión de trabajo → Turnos** (al marcar una sesión aparecen sus turnos debajo), categoría y columnas separadas (`Monto` y `Nota`).
- **Bitácora:** historial completo de movimientos con filtros por día (fecha de apertura de sesión), **Sesión de trabajo → Turnos**, tipo, categoría y persona, con columnas separadas (`Monto / Costo` y `Nota`).
- **Consumos:** consumo interno agrupado por persona y producto, filtrable por **Sesión de trabajo → Turnos**.
- **Exportación offline:** **CSV** (con BOM UTF-8 compatible con Excel y zona horaria del punto) y **PDF** (tablas separadas por sesión con subtotales en *Historial de ventas*, encabezado de alcance y tablas por sesión en *Bitácora*, más exportación de *Cortes* y *Consumos*).

### Configuración y respaldo
- **Puntos de servicio:** creación con continuidad/arrastre selectivo, **edición de nombre**, selección de zona horaria de México, cambio del punto activo global y cierre de puntos (los puntos cerrados quedan en solo lectura para consulta histórica).
- **Respaldo y restauración SQLite (`.db`):** exportación ejecutando `PRAGMA wal_checkpoint(TRUNCATE)` y restauración validando cabecera SQLite, integridad (`PRAGMA integrity_check`), `PRAGMA user_version == 1` y las 10 tablas del esquema de Stoko con rollback seguro ante errores.
- **Apariencia, notificaciones y experiencia adaptativa:** tema **Claro / Oscuro** (Material 3) con logo adaptable, notificaciones adaptativas (`SnackBar` flotante en la parte superior en móvil para no tapar la navegación inferior y toast con `toastification` arriba a la derecha en escritorio/tablet), sidebar colapsable en escritorio/tablet, `Drawer` + `NavigationBar` en móvil, soporte de escalado de texto hasta 200 % e íconos nativos configurados para Android, iOS, Linux, Windows, macOS y Web.

---

## Arquitectura y precisión

- **Arquitectura:** Clean Architecture + DDD por *feature* (`View → Cubit → UseCase → Repository → Drift DAO → SQLite`), con inyección de dependencias vía `get_it`, estado con `flutter_bloc` y navegación con `go_router`.
- **Precisión matemática sin `double`:**
  - En dominio y UI se usan Value Objects inmutables sobre `Decimal` (`Quantity` con escala 3 y `Money` con escala 2).
  - En SQLite (Drift) se almacenan enteros exactos en milésimas ($\times 1000$) para cantidades y centavos ($\times 100$) para montos.
- **Documentación técnica del repositorio:**
  - [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — capas, esquema Drift y dependencias.
  - [AGENTS.md](AGENTS.md) — reglas de desarrollo, UI y estándares del proyecto.

---

## Desarrollo y ejecución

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

> **Identificador de paquete:** `com.man.dev.stoko` · **Suite actual:** 210 pruebas unitarias, de DAOs en memoria, de widgets y de integración.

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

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
| Registro básico de ventas (monto opcional) y anulaciones | Facturación, impuestos, descuentos, tickets fiscales o caja compleja |
| Control exacto de cantidades (enteras o decimales) y empaques | Cuentas por cobrar/pagar o contabilidad financiera |

---

## Cómo funciona

Stoko se organiza alrededor de cuatro ideas simples:

1. **Catálogo global reutilizable:** das de alta tus categorías, productos (con su unidad base, decimales opcionales y presentaciones/empaques) y personal una sola vez, y los usas en todos tus puntos de servicio.
2. **Puntos de servicio con continuidad:** cada jornada, sede o evento es un punto independiente (`Activo` o `Cerrado`) con su propia zona horaria. Al abrir uno nuevo puedes:
   - **Empezar en cero** (`Bodega = 0`, `Venta = 0`).
   - **Traer sobrante y pasar todo a Bodega** (suma `Bodega + Venta` del punto origen y lo carga en Bodega).
   - **Traer sobrante tal como quedó** (conserva exactamente Bodega y Venta).
   - En los modos con arrastre puedes **desmarcar perecederos** (ej. pan o tortillas) para que no pasen al siguiente punto.
3. **Dos zonas y trazabilidad inmutable:** el stock nunca se edita «a mano». Toda variación ocurre dentro de una transacción atómica que registra un movimiento entre **Bodega** y **Venta**:
   - `Inventario inicial`, `Compra` (costo opcional), `Traspaso a Venta` (surtir), `Devolución a Bodega`, `Venta`, `Uso interno`, `Merma` y `Ajuste` (manual o por conteo físico).
4. **Cuadre y reportes verificables:** al cierre puedes comparar el inventario esperado contra tu conteo físico real usando la fórmula:

$$\text{Inicial} + \text{Compras} \pm \text{Ajustes} - \text{Ventas} - \text{Uso interno} - \text{Mermas} = \text{Saldo final (Bodega + Venta)}$$

---

## Qué tiene implementado actualmente

### Operación diaria
- **Ventas (registro básico):** captura rápida por buscador de SKU/nombre, soporte de presentaciones, listado ocultable/visible, filtros por categoría y anuladas, y **anulación total o parcial** con motivo y reversión exacta de stock.
- **Inventario › Existencias:** tablero por producto con saldos separados de **Bodega** y **Venta** (en unidad base y equivalencia en empaques), acciones rápidas de *Compra*, *Surtir*, *Devolver*, *Venta*, *Uso interno*, *Merma*, *Ajuste* y **Conteo físico rápido**.
- **Selector local de Punto de Servicio:** en **Existencias** y **Reportes** puedes cambiar temporalmente el punto consultado mediante la pastilla del encabezado sin alterar el punto global de la app (el punto global solo se cambia en **Configuración › Puntos de servicio**).

### Catálogos
- **Categorías:** alta, edición, código autogenerado en mayúsculas y activación/desactivación.
- **Productos:** SKU autogenerado editable, unidad base (`pza`, `kg`, `lt`, `paq`, `bolsa` u otra), soporte de decimales y **múltiples presentaciones/empaques** por producto (ej. *Caja 24*, *Caja 12*).
- **Personal:** catálogo ligero con nombre y alias opcional para etiquetar consumos internos o ventas.

### Reportes y exportación
- **Cuadre:** tabla comparativa de entradas, salidas, saldo esperado y captura de conteo real por producto con aplicación de ajustes/mermas.
- **Bitácora:** historial completo de movimientos con filtros por categoría, persona, tipo y estado.
- **Historial de cuadres:** guardado de cierres/cuadres por categoría con nota y diferencia registrada.
- **Consumo personal:** resumen agrupado por persona y producto.
- **Exportación:** resumen formateado listo para copiar a **WhatsApp**, exportación a **CSV** y exportación a **PDF** (global o filtrado por categoría).

### Configuración y respaldo
- **Puntos de servicio:** creación con continuidad/arrastre selectivo, selección de zona horaria de México, cambio del punto activo global y cierre de puntos (los puntos cerrados quedan en solo lectura para consulta histórica).
- **Respaldo y restauración SQLite (`.db`):** exportación ejecutando `PRAGMA wal_checkpoint(TRUNCATE)` y restauración validando cabecera, integridad (`PRAGMA integrity_check`) y esquema de Stoko con rollback seguro ante errores.
- **Apariencia y experiencia adaptativa:** tema **Claro / Oscuro** (Material 3) con logo adaptable, sidebar colapsable en escritorio/tablet, `Drawer` + `NavigationBar` en móvil, soporte de escalado de texto hasta 200 % e íconos nativos configurados para Android, iOS, Linux, Windows, macOS y Web.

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

> **Identificador de paquete:** `com.man.dev.stoko` · **Suite actual:** 157 pruebas unitarias, de DAOs en memoria, de widgets y de integración.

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

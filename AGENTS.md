# AGENTS.md
## Proyecto: Carga Masiva de Clientes (IBM i)

Archivo de referencia para agentes AI, cuentas adicionales y sesiones futuras. Preserva contexto operativo, convenciones y configuración crítica del proyecto.

---

## Resumen del Proyecto
- **Descripción**: Aplicación de carga masiva de clientes para IBM i
- **Repositorio**: https://github.com/earaujol/CargaMasiva
- **Tecnologías**: SQLRPGLE, SQL DDL, CL (IBM i native)
- **Estado**: En desarrollo (fase inicial)

---

## Estructura de Carpetas

```
CargaMasiva/
├── QSRCSQL/              # Fuentes SQL (tablas, vistas, DDL)
│   ├── MAESTRO_CLIENTES.table   # Tabla maestra de clientes
│   ├── Rules.mk          # Reglas de compilación SQL
│   └── .ibmi.json        # Configuración IBM i para QSRCSQL
├── QSRCPGM/              # Programas RPGLE/SQLRPGLE
│   ├── LDBCARGAP.SQLRPGLE       # Programa principal de carga
│   ├── MAESTRO_CLIENTES_CRUD.SQLRPGLE  # Módulo CRUD de servicio
│   ├── Rules.mk          # Reglas de compilación programas
│   └── .ibmi.json        # Configuración IBM i para QSRCPGM
├── QSRCDSPF/             # Display Files (pantallas de usuario)
│   ├── LDBCARGA.dspf     # Pantalla para carga masiva (subfile)
│   ├── Rules.mk          # Reglas de compilación DSPF
│   └── .ibmi.json        # Configuración IBM i para QSRCDSPF
├── QSRCFIL/              # Archivos de datos DDS (no se usa, usar SQL)
├── iproj.json            # Configuración del proyecto
├── .env                  # Variables de entorno locales
├── Rules.mk              # Reglas de compilación raíz
└── AGENTS.md             # Este archivo
```

---

## Configuración Crítica del Entorno

### `.env` (NO modificar hardcodeado sin sincronizar entre agentes)
```bash
LIBL=QGPL QTEMP            # Lista de librerías (mantener orden)
CURLIB=EARAUJOL1           # Biblioteca actual/destino de compilación
```

### `iproj.json` (Configuración del proyecto)
```json
{
  "description": "Carga Masiva de clientes",
  "repository": "https://github.com/earaujol/CargaMasiva",
  "curlib": "&CURLIB"
}
```

**Nota**: El placeholder `&CURLIB` permite que cada agente/sesión use su propia biblioteca. Verificar `.env` antes de compilar.

---

## Convenciones de Desarrollo

### SQL DDL (Tablas y Vistas)
✅ **DO** - Usar `CREATE OR REPLACE TABLE` con system names
✅ **DO** - Incluir metadata con comments `%METADATA` / `%EMETADATA`
✅ **DO** - Documentar con `COMMENT ON TABLE` y `COMMENT ON COLUMN`
✅ **DO** - Usar constrains CHECK para validaciones de dominio
✅ **DO** - Nombres largos descriptivos (snake_case) + system names cortos

❌ **DON'T** - Crear Physical Files (PF) o Logical Files (LF) con DDS
❌ **DON'T** - Omitir comentarios de documentación
❌ **DON'T** - Hardcodear nombres de biblioteca en DDL

### Ejemplo de Convención (MAESTRO_CLIENTES.table)
```sql
--%METADATA
-- %TEXT Maestro de clientes
--%EMETADATA
create or replace table MAESTRO_CLIENTES
for system name TSTAMSTCLI  -- System name: max 10 caracteres
(
 ID_CLIENTE        for column IDCLIENTE integer
                   generated always as identity (start with 1, increment by 1),
 NOMBRES_CLIENTE   for column NOMCLIENTE varchar(100)  not null default '',
 -- ...
)
rcdfmt TSTRMSTCLI;  -- Record format name

COMMENT ON TABLE TSTAMSTCLI
  IS 'Tabla maestra de clientes';

COMMENT ON COLUMN TSTAMSTCLI (
 ID_CLIENTE       is 'Identificador único del cliente',
 -- ...
);
```

---

## Compilación y Construcción

### Reglas Principales
- **`Rules.mk`** (raíz): Define submódulos `QSRCSQL`
- **`QSRCSQL/Rules.mk`**: Reglas específicas para compilación SQL
- **`.ibmi.json`**: Configuración CCSID y parámetros de compilación IBM i

### Compilación Manual (desde VS Code)
1. Abrir terminal
2. Validar `.env` para CURLIB y LIBL correctos
3. Ejecutar: `make` (usa Rules.mk)

**Importante**: Si cambias de agente/cuenta, verificar que `CURLIB` en `.env` sea correcto antes de compilar. Evitar contaminar bibliotecas compartidas.

---

## Archivos Activos y Documentación

| Archivo | Propósito | Última Actualización |
|---------|-----------|---------------------|
| [MAESTRO_CLIENTES.table](QSRCSQL/MAESTRO_CLIENTES.table) | Tabla SQL maestra de clientes | Activo |
| [LDBCARGA.dspf](QSRCDSPF/LDBCARGA.dspf) | Display File - Pantalla de carga masiva con subfile | 2026-07-26 |
| [LDBCARGAP.SQLRPGLE](QSRCPGM/LDBCARGAP.SQLRPGLE) | Programa principal - Orquesta carga desde IFS | 2026-07-26 |
| [MAESTRO_CLIENTES_CRUD.SQLRPGLE](QSRCPGM/MAESTRO_CLIENTES_CRUD.SQLRPGLE) | Módulo CRUD - Operaciones INSERT/READ/UPDATE/DELETE | 2026-07-26 |
| [iproj.json](iproj.json) | Config proyecto IBM i | Activo |
| [.env](.env) | Vars de entorno (LIBL, CURLIB) | Activo |
| [Rules.mk](Rules.mk) | Reglas de compilación raíz | Activo |

---

## Contexto para Múltiples Agentes/Cuentas

### ✅ SI cambias de agente, sesión o cuenta:
1. **Preservar** `.env`, `iproj.json`, `Rules.mk`
2. **Verificar** que `CURLIB` en `.env` sea válido para tu usuario/biblioteca
3. **No hardcodear** nombres de biblioteca en fuentes SQL (usar `&CURLIB` si aplica)
4. **Sincronizar** LIBL con la configuración esperada antes de compilar
5. **Documentar** en commit/comment cualquier cambio a `.env` o configuración

### ❌ SI quieres evitar problemas:
- No modificar `.env` sin informar a otros agentes
- No compilar sin verificar CURLIB activa
- No pushear `.env` con valores hardcodeados específicos del usuario
- No cambiar la estructura de QSRCSQL sin actualizar Rules.mk

---

## Próximos Pasos (Desarrollo Futuro)

- [x] Crear tabla MAESTRO_CLIENTES (SQL DDL)
- [x] Crear Display File LDBCARGA (pantalla de carga)
- [x] Crear módulo MAESTRO_CLIENTES_CRUD (operaciones CRUD)
- [x] Crear programa LDBCARGAP (orquestación principal)
- [x] Implementar lectura desde archivo CSV en IFS
- [x] Separar fases: vista previa (F9) e inserción (F1)
- [ ] Implementar lectura automática de CSV con parser
- [ ] Compilar y probar en IBM i
- [ ] Crear vistas SQL para reportes de carga
- [ ] Agregar pruebas unitarias
- [ ] Documentar API pública del módulo CRUD
- [ ] Optimizar para carga masiva (lotes, transacciones, performance)

---

## Contacto y Referencias

**Usuario Responsable**: earaujol (GitHub)  
**Repositorio**: https://github.com/earaujol/CargaMasiva  
**Configuración Local**: Ver `.env` y `iproj.json`

---

## Historial de Cambios

| Fecha | Cambio | Agente/Usuario |
|-------|--------|----------------|
| 2026-07-26 | Creación de AGENTS.md para preservar contexto inter-agentes | Copilot (Session Init) |
| 2026-07-26 | Creación de DSPF, módulo CRUD y programa principal de carga | Copilot (Carga Masiva v1.0) |
| 2026-08-10 | Revisión v1.1: Lectura desde archivo, fases separadas (F9=leer, F1=insertar) | Copilot (Carga Masiva v1.1) |

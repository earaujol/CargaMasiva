# Carga Masiva de Clientes - Guía Técnica

## Resumen Ejecutivo

Este documento describe la arquitectura, flujo y responsabilidades de los componentes involucrados en el sistema de **carga masiva de clientes** desde archivo Excel hacia la tabla `MAESTRO_CLIENTES` en IBM i.

---

## Arquitectura de Componentes

### Diagrama de Flujo

```
[Usuario]
    ↓
[Pantalla DSPF - LDBCARGA]  ← Display File (DDS)
    ↓ (F9 = Cargar)
[Programa LDBCARGAP]        ← Orquestador principal (SQLRPGLE)
    ├─→ [Lectura IFS] ← /home/EARAUJOL/carga_clientes.xlsx
    ├─→ [Parseo] ← Datos en estructura dsCliente
    └─→ [Módulo MAESTRO_CLIENTES_CRUD] ← Operaciones CRUD
        └─→ [Base de Datos] ← Tabla MAESTRO_CLIENTES (TSTAMSTCLI)
```

### Responsabilidades por Componente

| Componente | Responsabilidad | Archivo |
|-----------|-----------------|---------|
| **LDBCARGA.dspf** | UI - Presentar pantalla de carga y subfile de resultados | QSRCDSPF/LDBCARGA.dspf |
| **LDBCARGAP.sqlrpgle** | Orquestación - Controlar flujo, UI y lectura de IFS | QSRCPGM/LDBCARGAP.sqlrpgle |
| **MAESTRO_CLIENTES_CRUD.sqlrpgle** | CRUD - Insertar, leer, actualizar y eliminar clientes | QSRCPGM/MAESTRO_CLIENTES_CRUD.sqlrpgle |
| **MAESTRO_CLIENTES (SQL)** | Datos - Almacenamiento de clientes | QSRCSQL/MAESTRO_CLIENTES.table |

---

## Flujo de Carga Masiva (Step-by-step)

### 1. Usuario Presiona F9 en Pantalla Principal

```
LDBCARGA (MNSCREEN)
  ├─ Mostrar estado: "Registros procesados: 0, Insertados: 0, Errores: 0"
  ├─ Mensaje: "Presione F9 para cargar datos..."
  └─ F9 → Dispara LoadDataFromIFS
```

### 2. LDBCARGAP Inicia Carga

```rpgle
BEGSR LoadDataFromIFS;
  wRegCnt = 0;
  wInsert = 0;
  wErrors = 0;
  RCDNBR = 0;
  
  // Limpiar subfile
  *IN41 = *ON;
  WRITE CARGCTL;
  *IN41 = *OFF;
  
  // Procesar datos (simulados o desde IFS)
  EXSR ProcessSampleData;
ENDSR;
```

### 3. Procesar Registros

Para cada cliente del archivo Excel:

```rpgle
dsCliente.NOMCLIENTE = 'Juan García López';
dsCliente.TIPCLIENTE = 'N';      // N=Natural, J=Jurídico
dsCliente.CODGENERO = 'M';       // M=Masculino, F=Femenino
dsCliente.FECNACIMIE = %DATE('1990-05-15');

EXSR ProcessRecordInsert;
```

### 4. Insertar en Base de Datos

```rpgle
lResult = MAESTRO_CLIENTES_db_Insert(dsCliente);

IF lResult.success;
  wInsert += 1;
  SFMENSAJE = 'OK - Insertado';
ELSE;
  wErrors += 1;
  SFMENSAJE = %TRIM(lResult.dsError.errorMsg);
ENDIF;

// Agregar fila al subfile
RCDNBR += 1;
WRITE CARGSFIL;
```

### 5. Mostrar Resultados en Pantalla

```
CARGCTL (Subfile Controller)
  ├─ Mostrar registros procesados
  ├─ Mostrar estadísticas:
  │   - Registros Procesados: 3
  │   - Registros Insertados: 2
  │   - Registros con Error: 1
  └─ Subfile CARGSFIL con detalles de cada registro
      ├─ ID | Nombre | Tipo | Género | Fecha | Mensaje
      ├─ [1] Juan García López | N | M | 1990-05-15 | OK - Insertado
      ├─ [2] María Rodríguez | N | F | 1985-08-22 | OK - Insertado
      └─ [0] Datos inválidos | J | X | [error] | Validación fallida
```

---

## Módulo CRUD - Operaciones

### MAESTRO_CLIENTES_db_Insert

**Responsabilidad**: Insertar nuevo cliente validando datos.

```rpgle
DCL-PROC MAESTRO_CLIENTES_db_Insert EXPORT;
  DCL-PI *N LIKEDS(dsInsertResult);
    pCliente LIKEDS(dsCliente);
  END-PI;
  
  // 1. Validar datos
  IF (pCliente.NOMCLIENTE = '' OR 
      pCliente.TIPCLIENTE NOT IN ('N', 'J') OR
      pCliente.CODGENERO NOT IN ('M', 'F'));
    // Retornar error de validación
  ENDIF;
  
  // 2. Ejecutar INSERT SQL
  EXEC SQL
    INSERT INTO MAESTRO_CLIENTES
      (NOMCLIENTE, TIPCLIENTE, CODGENERO, FECNACIMIE)
    VALUES
      (:pCliente.NOMCLIENTE, :pCliente.TIPCLIENTE, 
       :pCliente.CODGENERO, :pCliente.FECNACIMIE);
  
  // 3. Retornar resultado
  RETURN lResult;
END-PROC;
```

**Validaciones**:
- `NOMCLIENTE` no puede estar vacío
- `TIPCLIENTE` debe ser 'N' (Natural) o 'J' (Jurídico)
- `CODGENERO` debe ser 'M' (Masculino) o 'F' (Femenino)
- `FECNACIMIE` debe ser fecha válida

### Estructura de Resultado (dsInsertResult)

```rpgle
DCL-DS dsInsertResult QUALIFIED;
  success      IND;              // *ON = éxito, *OFF = error
  lastID       INT(10:0);        // ID del cliente insertado
  rowCount     INT(10:0);        // Filas afectadas (1 = OK, 0 = error)
  dsError      LIKEDS(dsError);  // Detalles del error
END-DS;

DCL-DS dsError QUALIFIED;
  errorCode    CHAR(5);          // Código SQL o validación
  errorMsg     VARCHAR(256);     // Mensaje descriptivo
  errorStatus  CHAR(1);          // 'S' = Éxito, 'E' = Error
END-DS;
```

---

## Lectura de Archivo Excel desde IFS

### Situación Actual: Datos de Ejemplo

La implementación actual incluye datos de ejemplo para demostración. Para leer archivos Excel reales desde `/home/EARAUJOL/carga_clientes.xlsx`, se requiere una de estas estrategias:

### Alternativa 1: Convertir Excel a CSV

```bash
# En el IFS, convertir XLSX a CSV previamente
# Usar libreoffice o herramienta externa en Linux
libreoffice --headless --convert-to csv carga_clientes.xlsx
```

Luego en RPG:

```rpgle
BEGSR ReadExcelFile;
  // Abrir archivo delimitado
  FD_OPEN('/home/EARAUJOL/carga_clientes.csv', 'r');
  
  DOW *NOT wEOF;
    FD_READ(wRecordLine);
    
    // Parsear campos delimitados
    // nombre|tipo|genero|fecha_nac
    
    EXSR InsertRecord;
  ENDDO;
  
  FD_CLOSE();
ENDSR;
```

### Alternativa 2: Usar XMLSERVICE

Si el sistema tiene XMLSERVICE disponible:

```rpgle
// Leer XLSX con XMLSERVICE
// Convertir estructura JSON/XML a RPG structures
```

### Alternativa 3: Usar Librería XLSX

Si existe librería XLSX en el sistema IBM i:

```rpgle
DCL-PR OpenExcel EXTPGM('XLSOPN');
  pFile VARCHAR(256) VALUE;
  pFileID INT(10:0);
END-PR;

// Usar procedimientos de lectura XLSX
```

---

## Compilación

### Requisitos Previos

1. **Verificar `.env`**:
   ```bash
   LIBL=QGPL QTEMP GAMES400
   CURLIB=EARAUJOL1
   ```

2. **Verificar `iproj.json`**:
   ```json
   {
     "description": "Carga Masiva de clientes",
     "curlib": "&CURLIB"
   }
   ```

### Comandos de Compilación

```bash
# Compilar todo
make

# O compilar específicos
make -C QSRCSQL     # SQL DDL
make -C QSRCPGM     # Programas SQLRPGLE
make -C QSRCDSPF    # Display Files
```

### Orden de Compilación Recomendado

1. **QSRCSQL** - Crear tabla MAESTRO_CLIENTES
2. **QSRCPGM** - Compilar módulo CRUD, luego programa principal
3. **QSRCDSPF** - Display Files

---

## Pruebas Unitarias

### Prueba 1: Insertar Cliente Válido

**Datos de Entrada**:
```rpgle
dsCliente.NOMCLIENTE = 'Test Cliente';
dsCliente.TIPCLIENTE = 'N';
dsCliente.CODGENERO = 'M';
dsCliente.FECNACIMIE = %DATE('1990-01-01');
```

**Resultado Esperado**:
- `lResult.success` = *ON
- `lResult.lastID` > 0
- Registro insertado en base de datos

### Prueba 2: Rechazar Validación

**Datos de Entrada**:
```rpgle
dsCliente.NOMCLIENTE = '';          // Vacío
dsCliente.TIPCLIENTE = 'X';         // Inválido
dsCliente.CODGENERO = 'M';
```

**Resultado Esperado**:
- `lResult.success` = *OFF
- `lResult.dsError.errorCode` = 'VAL01'
- No se inserta registro

---

## Troubleshooting

| Problema | Causa Probable | Solución |
|----------|----------------|----------|
| Programa no compila | CURLIB no válido | Verificar `.env` y LIBL |
| Error: Tabla no encontrada | Tabla SQL no compilada | Ejecutar `make -C QSRCSQL` |
| Display File no aparece | DSPF no compilado | Ejecutar `make -C QSRCDSPF` |
| Error SQL -016 | Campos de estructura no coinciden | Verificar EXTNAME en MAESTRO_CLIENTES |
| Datos no se insertan | Validación fallida | Revisar valores: TIPCLIENTE y CODGENERO |

---

## Referencias

- [MAESTRO_CLIENTES.table](../QSRCSQL/MAESTRO_CLIENTES.table) - Definición de tabla SQL
- [Reglas de Arquitectura](../Reglas/arquitectura.md) - Principios SOLID
- [Reglas CRUD](../Reglas/sqlrpgle_crud.md) - Patrones de operaciones CRUD
- [AGENTS.md](../AGENTS.md) - Contexto del proyecto

---

**Última Actualización**: 2026-07-26  
**Autor**: Copilot (Carga Masiva v1.0)  
**Estado**: Prototipo Funcional

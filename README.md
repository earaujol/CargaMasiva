# README - Carga Masiva de Clientes v1.0

## Descripción General

Sistema de carga masiva de clientes desde archivo Excel para IBM i. Incluye:
- Display File con interfaz de usuario
- Pantalla de carga con subfile
- Módulo CRUD para operaciones de base de datos
- Programa principal de orquestación

---

## Estructura de Proyecto

```
CargaMasiva/
├── QSRCSQL/
│   ├── MAESTRO_CLIENTES.table       # Tabla SQL de clientes
│   ├── Rules.mk                     # Reglas SQL
│   └── .ibmi.json
├── QSRCPGM/
│   ├── LDBCARGAP.SQLRPGLE           # Programa principal
│   ├── MAESTRO_CLIENTES_CRUD.SQLRPGLE  # Módulo CRUD
│   ├── Rules.mk                     # Reglas de compilación
│   └── .ibmi.json
├── QSRCDSPF/
│   ├── LDBCARGA.dspf                # Display File
│   ├── Rules.mk                     # Reglas DDS
│   └── .ibmi.json
├── AGENTS.md                        # Contexto del proyecto
├── CARGA_MASIVA_GUIA_TECNICA.md     # Documentación técnica
└── iproj.json                       # Configuración IBM i
```

---

## Requisitos Previos

1. **IBM i** con compiladores:
   - SQLRPGLE/RPGLE
   - DDS (Display Files)

2. **Configuración de Entorno** (`.env`):
   ```bash
   LIBL=QGPL QTEMP GAMES400
   CURLIB=EARAUJOL1
   ```

3. **Tabla SQL compilada**:
   ```bash
   make -C QSRCSQL
   ```

---

## Compilación

### Compilar TODO

```bash
make
```

### Compilar por Componente

```bash
# Display Files
make -C QSRCDSPF

# Programas y módulos SQLRPGLE
make -C QSRCPGM

# Tabla SQL
make -C QSRCSQL
```

### Verificar Compilación

```bash
# Ver objetos compilados en biblioteca CURLIB
DSPLIB LIB(EARAUJOL1)
```

---

## Ejecución

### Iniciar Programa

```
CALL LDBCARGAP
```

### Pantalla Principal

1. **F9** = Leer desde archivo Excel (IFS)
2. **F1** = Insertar registros en base de datos
3. **F12** = Salir del programa

### Flujo de Operación

**Paso 1: Leer Archivo (F9)**
- Lee datos desde `/home/EARAUJOL/carga_clientes.csv`
- Carga registros en subfile para vista previa
- Muestra: Nombres, Tipo, Género, Fecha Nacimiento
- Permite revisar los datos antes de insertar

**Paso 2: Insertar en BD (F1)**
- Inserta todos los registros del subfile en la tabla MAESTRO_CLIENTES
- Valida cada registro antes de insertar
- Asigna ID automáticamente (IDENTITY)
- Muestra resultado: Éxito o mensaje de error

### Pantalla de Resultados

- **Subfile** con lista de registros procesados
- **Estadísticas**:
  - Registros Procesados
  - Registros Insertados
  - Registros con Error
- **Estado** de cada registro (OK, Error, Validación fallida)

---

## Funcionalidades

### Pantalla DSPF (LDBCARGA)

- Interfaz amigable de 27x132
- Subfile con las siguientes columnas:
  - ID Cliente (IDCLIENTE)
  - Nombre Cliente (NOMCLIENTE)
  - Tipo Cliente (TIPCLIENTE: N/J)
  - Género (CODGENERO: M/F)
  - Fecha Nacimiento (FECNACIMIE)
  - Mensaje de estado

### Módulo CRUD (MAESTRO_CLIENTES_CRUD)

Procedimientos disponibles:

1. **MAESTRO_CLIENTES_db_Insert**
   - Inserta nuevo cliente
   - Valida datos antes de insertar
   - Retorna ID del cliente insertado

2. **MAESTRO_CLIENTES_db_Read**
   - Lee cliente por ID
   - Retorna estructura completa

3. **MAESTRO_CLIENTES_db_Update**
   - Actualiza cliente existente
   - Retorna filas afectadas

4. **MAESTRO_CLIENTES_db_Delete**
   - Elimina cliente por ID
   - Retorna resultado de operación

### Programa Principal (LDBCARGAP)

- Orquestación de flujo
- Control de pantalla DSPF
- Lectura de datos (simulados actualmente)
- Procesamiento de registros
- Llamadas a módulo CRUD

---

## Datos de Ejemplo

Actualmente, el programa carga 4 clientes de ejemplo:

1. Juan García López (Natural, Masculino, 1990-05-15)
2. María Rodríguez Flores (Natural, Femenino, 1985-08-22)
3. Empresa Comercial S.A. (Jurídica, 2000-01-01)
4. Carlos Mendoza Díaz (Natural, Masculino, 1992-03-10)

---

## Lectura de Archivo Excel (IFS)

### Formato del Archivo

El programa espera archivo CSV (delimitado por tuberías `|`) en:
```
/home/EARAUJOL/carga_clientes.csv
```

**Estructura de línea**:
```
Nombres_Cliente|Tipo_Cliente|Género|Fecha_Nacimiento
Juan García López|N|M|1990-05-15
María Rodríguez|N|F|1985-08-22
Empresa XYZ|J|M|2000-01-01
```

### Cómo Preparar el Archivo

#### Opción 1: Convertir Excel a CSV (Recomendado)

**En Linux/Unix**:
```bash
# Usar LibreOffice
libreoffice --headless --convert-to csv carga_clientes.xlsx

# O usar Python
python3 -c "
import pandas as pd
df = pd.read_excel('carga_clientes.xlsx', sheet_name=0)
df.to_csv('carga_clientes.csv', sep='|', index=False, header=False)
"
```

**En Windows**:
```powershell
# Usar Excel o herramienta de conversión
# O guardar como CSV y reemplazar delimitador con |
```

#### Opción 2: Usar CPYTOIMPF en IBM i

```cl
CPYTOIMPF FROMSTMF('/path/to/archivo.xlsx') 
          TBL(LIBNAME/TABNAME) 
          DELIM('|') 
          RCDDEL(*CRLF)
```

### Archivo de Ejemplo

Se incluye archivo de ejemplo:
```
📄 /home/EARAUJOL/carga_clientes.csv
```

**Contenido**:
```
Juan García López|N|M|1990-05-15
María Rodríguez Flores|N|F|1985-08-22
Empresa Comercial S.A.|J|M|2000-01-01
Carlos Mendoza Díaz|N|M|1992-03-10
```

---

## Validaciones

El programa valida:

- **NOMCLIENTE**: No puede estar vacío (máximo 100 caracteres)
- **TIPCLIENTE**: Debe ser 'N' (Natural) o 'J' (Jurídico)
- **CODGENERO**: Debe ser 'M' (Masculino) o 'F' (Femenino)
- **FECNACIMIE**: Debe ser fecha válida

---

## Manejo de Errores

### Errores de Validación

Código: `VAL01`  
Mensaje: "Validación fallida: Datos incompletos o inválidos"

### Errores SQL

Se capturan automáticamente con `SQLCODE` y `SQLERRMC`.

---

## Documentación Técnica

Ver [CARGA_MASIVA_GUIA_TECNICA.md](CARGA_MASIVA_GUIA_TECNICA.md) para:
- Arquitectura detallada
- Flujo de carga paso a paso
- Estructura de data structures
- Guía de troubleshooting

---

## Contexto del Proyecto

Ver [AGENTS.md](AGENTS.md) para:
- Estructura general del proyecto
- Convenciones de desarrollo
- Configuración de entorno
- Próximos pasos

---

## Contacto y Referencias

- **Repositorio**: https://github.com/earaujol/CargaMasiva
- **Biblioteca Principal**: EARAUJOL1
- **Última Actualización**: 2026-07-26

---

## Estado del Proyecto

✅ **Prototipo Funcional (v1.1)**

- [x] Tabla MAESTRO_CLIENTES
- [x] Display File LDBCARGA
- [x] Módulo CRUD
- [x] Programa Principal
- [x] Lectura de datos con vista previa (F9)
- [x] Inserción selectiva en BD (F1)
- [ ] Lectura automática de CSV desde IFS
- [ ] Compilación en IBM i
- [ ] Pruebas de integración

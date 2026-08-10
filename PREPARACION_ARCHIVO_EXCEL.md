# Preparación del Archivo Excel para Carga Masiva

## Ubicación Esperada

```
/home/EARAUJOL/carga_clientes.csv
```

---

## Formato de Archivo

### Estructura CSV Delimitado por Pipes (|)

```
Nombres_Cliente|Tipo_Cliente|Género|Fecha_Nacimiento
Juan García López|N|M|1990-05-15
María Rodríguez|N|F|1985-08-22
Empresa XYZ|J|M|2000-01-01
```

### Definición de Columnas

| Columna | Tipo | Tamaño | Valores Permitidos | Ejemplo |
|---------|------|--------|-------------------|---------|
| **Nombres_Cliente** | VARCHAR | 100 | Cualquier texto | Juan García López |
| **Tipo_Cliente** | CHAR(1) | 1 | N = Natural<br>J = Jurídico | N |
| **Género** | CHAR(1) | 1 | M = Masculino<br>F = Femenino | M |
| **Fecha_Nacimiento** | DATE | 10 | Formato: YYYY-MM-DD | 1990-05-15 |

---

## Cómo Preparar el Archivo

### Opción 1: Convertir Excel en Windows

#### Usando Excel:
1. Abrir archivo `carga_clientes.xlsx`
2. Seleccionar datos (sin encabezado si no se desea)
3. Guardar Como → CSV (MS-DOS) o CSV (Delimitado por comas)
4. Reemplazar comas con pipes (|) usando Find & Replace

#### Usando PowerShell:
```powershell
# Leer Excel y convertir a CSV con delimitador |
$excel = New-Object -ComObject Excel.Application
$book = $excel.Workbooks.Open("C:\Users\earau\carga_clientes.xlsx")
$sheet = $book.Sheets(1)

$csv = @()
For ($row = 1; $row -le $sheet.UsedRange.Rows.Count; $row++) {
    $line = ""
    For ($col = 1; $col -le 4; $col++) {
        $cell = $sheet.Cells($row, $col).Value
        $line += $cell + "|"
    }
    $csv += $line.TrimEnd("|")
}

$csv | Set-Content "carga_clientes.csv"
```

#### Usando Python:
```python
import pandas as pd

# Leer Excel
df = pd.read_excel('carga_clientes.xlsx', sheet_name=0)

# Guardar como CSV con delimitador |
df.to_csv('carga_clientes.csv', sep='|', index=False, header=False)

print(f"Archivo guardado con {len(df)} registros")
```

### Opción 2: Convertir en Linux/Unix

```bash
# Usar LibreOffice
libreoffice --headless --convert-to csv --outdir . carga_clientes.xlsx

# Luego reemplazar comas con pipes
sed 's/,/|/g' carga_clientes.csv > carga_clientes_temp.csv
mv carga_clientes_temp.csv carga_clientes.csv

# O usar csvkit
csvcut -c 1,2,3,4 carga_clientes.xlsx | sed 's/,/|/g' > carga_clientes.csv

# O usar Python (más recomendado)
python3 -c "
import pandas as pd
df = pd.read_excel('carga_clientes.xlsx', sheet_name=0)
df.to_csv('carga_clientes.csv', sep='|', index=False, header=False)
"
```

### Opción 3: Crear Manualmente

Crear archivo de texto plano con contenido:
```
Juan García López|N|M|1990-05-15
María Rodríguez|N|F|1985-08-22
Empresa XYZ|J|M|2000-01-01
```

Guardar como: `carga_clientes.csv`

---

## Validaciones

El programa valida automáticamente:

✅ **Nombres_Cliente**
- No puede estar vacío
- Máximo 100 caracteres

✅ **Tipo_Cliente**
- Solo 'N' o 'J'
- Si otro valor → Error de validación

✅ **Género**
- Solo 'M' o 'F'
- Si otro valor → Error de validación

✅ **Fecha_Nacimiento**
- Formato: YYYY-MM-DD
- Debe ser fecha válida
- Si formato incorrecto → Error de conversión

---

## Ejemplo Completo

### Archivo: carga_clientes.csv

```csv
Juan García López|N|M|1990-05-15
María Rodríguez Flores|N|F|1985-08-22
Empresa Comercial S.A.|J|M|2000-01-01
Carlos Mendoza Díaz|N|M|1992-03-10
Roberto Silva|N|M|1988-11-30
Ing. Consultoría LTDA|J|M|1995-06-20
Ana Patricia López|N|F|1993-07-12
```

### Resultado en LDBCARGA (Subfile)

```
ID      Nombre Cliente        Tipo G Fecha      Mensaje
===     ==================    ==== = ==========  ==================
[0]     Juan García López      N   M 1990-05-15 Listo para insertar
[0]     María Rodríguez Fl     N   F 1985-08-22 Listo para insertar
[0]     Empresa Comercial      J   M 2000-01-01 Listo para insertar
[0]     Carlos Mendoza Díaz    N   M 1992-03-10 Listo para insertar
[0]     Roberto Silva          N   M 1988-11-30 Listo para insertar
[0]     Ing. Consultoría LT    J   M 1995-06-20 Listo para insertar
[0]     Ana Patricia López     N   F 1993-07-12 Listo para insertar
```

### Después de Insertar (F1)

```
ID      Nombre Cliente        Tipo G Fecha      Mensaje
===     ==================    ==== = ==========  ==================
1       Juan García López      N   M 1990-05-15 OK - Insertado (ID: 1)
2       María Rodríguez Fl     N   F 1985-08-22 OK - Insertado (ID: 2)
3       Empresa Comercial      J   M 2000-01-01 OK - Insertado (ID: 3)
4       Carlos Mendoza Díaz    N   M 1992-03-10 OK - Insertado (ID: 4)
5       Roberto Silva          N   M 1988-11-30 OK - Insertado (ID: 5)
6       Ing. Consultoría LT    J   M 1995-06-20 OK - Insertado (ID: 6)
7       Ana Patricia López     N   F 1993-07-12 OK - Insertado (ID: 7)
```

---

## Troubleshooting

| Problema | Causa | Solución |
|----------|-------|----------|
| "No se encontraron registros" | Archivo no existe o está vacío | Verificar ruta: `/home/EARAUJOL/carga_clientes.csv` |
| Error de validación en género | Valor diferente a M/F | Revisar columna género, solo M o F |
| Error de validación en tipo cliente | Valor diferente a N/J | Revisar columna tipo, solo N o J |
| Error de fecha | Formato incorrecto | Usar formato YYYY-MM-DD |
| Caracteres especiales corrompidos | Encoding incorrecto | Guardar CSV como UTF-8 |
| Delimitador incorrecto | Archivo con comas en lugar de pipes | Convertir comas a pipes (|) |

---

## Herramientas Recomendadas

- **Python + Pandas**: Más flexible y confiable
- **LibreOffice**: Disponible en Linux
- **Visual Studio Code**: Para editar CSV manualmente
- **csvkit**: Herramientas de línea de comandos para CSV

---

## Archivo de Ejemplo

Se proporciona archivo de ejemplo con datos de prueba en:
```
/home/EARAUJOL/carga_clientes.csv
```

Usarlo como referencia para el formato y estructura.

---

**Última Actualización**: 2026-08-10  
**Versión**: 1.1

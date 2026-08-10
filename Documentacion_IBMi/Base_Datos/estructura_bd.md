# Estructura de Base de Datos Propuesta

## Alcance
- Se listan las tablas/archivos y su clave funcional reportada en la guía.
- En esta sección no se detallan tipos de dato ni longitudes por campo.

## Resumen
- Total de tablas identificadas: **16**
- Total de módulos funcionales: **15**

| Módulo | # Tablas |
|---|---:|
| 1. ARCHIVOS COMUNES | 9 |
| 2. CLIENTES | 2 |
| 3. CUENTAS DE DETALLE | 1 |
| 4. CONTABILIDAD | 3 |
| 5. SEGURIDAD | 1 |

## Tablas por módulo

### 1. ARCHIVOS COMUNES
| Tabla | Descripción | Clave reportada |
|---|---|---|
| `CNOFC` | Archivo de Referencias del Sistema o de Datos Comunes. | Código de la Tabla, Código del Registro |
| `IBSDD` | Diccionario de Datos del IBS | No tiene clave |
| `IBTBL` | Archivo de Referencias Cruzadas para manejo de Intersucursales. | No especificada en documento |
| `TRANS` | Archivo histórico de transacciones | No especificada en documento |
| `TTRAN` | Archivo Maestro de Transacciones del día. | Banco, Sucursal, Moneda, Cuenta Contable, Cuenta, Fecha |
| `CNTRLCNT` | Parámetros Generales del Sistema | Código de Banco |
| `CNTRLBRN` | Archivo de Sucursales | Código de Banco, Código de Sucursal |
| `CNTRLNUM` | Control de Numeración Automática de Operaciones. | Código de Aplicación, Tipo de Cuenta. |
| `CNTRLTAX` | Definiciones para el manejo de cobro de impuestos. | Código de Banco, Código de Impuesto. |

### 2. CLIENTES
| Tabla | Descripción | Clave reportada |
|---|---|---|
| `CUMST` | Archivo de Maestro de Clientes | Número del Cliente o Identificación del Cliente |
| `CUMAD` | Archivo de Direcciones de Correo y Beneficiarios de Operaciones/Clientes. | Número del Cliente/Operación, Tipo de Registro, Secuencia. |

### 3. CUENTAS DE DETALLE
| Tabla | Descripción | Clave reportada |
|---|---|---|
| `ACMST` | Archivo Maestro de Cuentas de Detalle | No tiene clave. |

### 4. CONTABILIDAD
| Tabla | Descripción | Clave reportada |
|---|---|---|
| `GLMST` | Maestro de Cuentas Contables. | Código de Banco, Moneda, Cuenta Contable |
| `INPUT` | Archivo de Asientos Contables Aprobados (Archivos Derivados). | Número del Lote y secuencia dentro del lote |
| `GLBLN` | Balances Generales | Banco, Sucursal, Moneda, Cuenta Contable |

### 5. SEGURIDAD
| Tabla | Descripción | Clave reportada |
|---|---|---|
| `USERS` | Archivo de Autorizaciones por menús | Código de Usuario, Menú, Opción. |

## Diagrama de BD (vista conceptual)
```mermaid
erDiagram
    CUMST ||--o{ CUMAD : tiene
    CUMST ||--o{ ACMST : cliente_cuenta
    GLMST ||--o{ GLBLN : balances
    GLMST ||--o{ INPUT : asientos
```

## Notas
- Para tablas con clave "No tiene clave", en implementación SQL conviene agregar `id` surrogate e índices por campos de consulta.
- Para diseño físico final, falta mapear tipos/longitudes desde un diccionario de datos detallado por campo.

## Diccionario de tablas normalizado (enriquecido)

Esta version amplia cada tabla con campos funcionales y operativos para facilitar el diseno fisico de la BD.

Criterios usados:
- PK basada en la clave funcional reportada; cuando no existe, se propone `id` tecnico.
- FK propuestas segun relaciones funcionales del documento y flujo transaccional.
- Se agregan campos de auditoria, control de version y observaciones en todas las tablas.

### 1. ARCHIVOS COMUNES

#### CNOFC
Descripcion: Archivo de Referencias del Sistema o de Datos Comunes.

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| codigo_tabla | VARCHAR | 20 | SI | NO | - |
| codigo_registro | VARCHAR | 20 | SI | NO | - |
| descripcion | VARCHAR | 120 | NO | NO | - |
| valor_texto | VARCHAR | 50 | NO | NO | - |
| valor_numerico | DECIMAL | 18,2 | NO | NO | - |
| vigencia_desde | DATE | - | NO | NO | - |
| vigencia_hasta | DATE | - | NO | NO | - |
| orden_visualizacion | INT | - | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_cnofc_pk`: (codigo_tabla, codigo_registro)
- `idx_cnofc_created_at`: (created_at)

#### IBSDD
Descripcion: Diccionario de Datos del IBS

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| id | BIGINT | - | SI | NO | - |
| descripcion | VARCHAR | 120 | NO | NO | - |
| valor_texto | VARCHAR | 50 | NO | NO | - |
| valor_numerico | DECIMAL | 18,2 | NO | NO | - |
| vigencia_desde | DATE | - | NO | NO | - |
| vigencia_hasta | DATE | - | NO | NO | - |
| orden_visualizacion | INT | - | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_ibsdd_pk`: (id)
- `idx_ibsdd_created_at`: (created_at)

#### IBTBL
Descripcion: Archivo de Referencias Cruzadas para manejo de Intersucursales.

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| id | BIGINT | - | SI | NO | - |
| descripcion | VARCHAR | 120 | NO | NO | - |
| valor_texto | VARCHAR | 50 | NO | NO | - |
| valor_numerico | DECIMAL | 18,2 | NO | NO | - |
| vigencia_desde | DATE | - | NO | NO | - |
| vigencia_hasta | DATE | - | NO | NO | - |
| orden_visualizacion | INT | - | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_ibtbl_pk`: (id)
- `idx_ibtbl_created_at`: (created_at)

#### TRANS
Descripcion: Archivo histórico de transacciones

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| id_transaccion | BIGINT | - | SI | NO | - |
| numero_registro_relativo | VARCHAR | 30 | NO | NO | - |
| codigo_banco | VARCHAR | 20 | NO | NO | - |
| codigo_sucursal | VARCHAR | 20 | NO | NO | - |
| codigo_moneda | VARCHAR | 20 | NO | NO | - |
| cuenta_contable | VARCHAR | 24 | NO | SI | GLMST.cuenta_contable |
| numero_cuenta | VARCHAR | 24 | NO | SI | ACMST.numero_cuenta |
| id_cliente | VARCHAR | 30 | NO | SI | CUMST.id_cliente |
| fecha_operacion | DATE | - | NO | NO | - |
| fecha_valor | DATE | - | NO | NO | - |
| hora_operacion | TIME | - | NO | NO | - |
| tipo_movimiento | VARCHAR | 20 | NO | NO | - |
| debito_credito | CHAR | 1 | NO | NO | - |
| monto | DECIMAL | 18,2 | NO | NO | - |
| saldo_anterior | DECIMAL | 18,2 | NO | NO | - |
| saldo_posterior | DECIMAL | 18,2 | NO | NO | - |
| canal_origen | VARCHAR | 20 | NO | NO | - |
| terminal_origen | VARCHAR | 30 | NO | NO | - |
| referencia_externa | VARCHAR | 40 | NO | NO | - |
| estado_transaccion | VARCHAR | 20 | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_trans_pk`: (id_transaccion)
- `idx_trans_reg_rel`: (numero_registro_relativo)
- `idx_trans_cuenta_fecha`: (numero_cuenta, fecha_operacion)
- `idx_trans_contable_fecha`: (cuenta_contable, fecha_operacion)
- `idx_trans_cliente_fecha`: (id_cliente, fecha_operacion)
- `idx_trans_created_at`: (created_at)

#### TTRAN
Descripcion: Archivo Maestro de Transacciones del día.

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| id_transaccion_dia | BIGINT | - | SI | NO | - |
| numero_registro_relativo | VARCHAR | 30 | NO | SI | TRANS.numero_registro_relativo |
| codigo_banco | VARCHAR | 20 | SI | NO | - |
| codigo_sucursal | VARCHAR | 20 | SI | NO | - |
| codigo_moneda | VARCHAR | 20 | SI | NO | - |
| cuenta_contable | VARCHAR | 24 | SI | SI | GLMST.cuenta_contable |
| numero_cuenta | VARCHAR | 24 | SI | SI | ACMST.numero_cuenta |
| id_cliente | VARCHAR | 30 | NO | SI | CUMST.id_cliente |
| fecha | DATE | - | SI | NO | - |
| fecha_valor | DATE | - | NO | NO | - |
| hora_operacion | TIME | - | NO | NO | - |
| tipo_movimiento | VARCHAR | 20 | NO | NO | - |
| debito_credito | CHAR | 1 | NO | NO | - |
| monto | DECIMAL | 18,2 | NO | NO | - |
| saldo_anterior | DECIMAL | 18,2 | NO | NO | - |
| saldo_posterior | DECIMAL | 18,2 | NO | NO | - |
| canal_origen | VARCHAR | 20 | NO | NO | - |
| terminal_origen | VARCHAR | 30 | NO | NO | - |
| referencia_externa | VARCHAR | 40 | NO | NO | - |
| estado_transaccion | VARCHAR | 20 | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_ttran_pk`: (id_transaccion_dia, codigo_banco)
- `idx_ttran_reg_rel`: (numero_registro_relativo)
- `idx_ttran_cuenta_fecha`: (numero_cuenta, fecha)
- `idx_ttran_contable_fecha`: (cuenta_contable, fecha)
- `idx_ttran_cliente_fecha`: (id_cliente, fecha)
- `idx_ttran_fecha`: (fecha)

#### CNTRLCNT
Descripcion: Parámetros Generales del Sistema

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| codigo_banco | VARCHAR | 20 | SI | NO | - |
| descripcion | VARCHAR | 120 | NO | NO | - |
| valor_texto | VARCHAR | 50 | NO | NO | - |
| valor_numerico | DECIMAL | 18,2 | NO | NO | - |
| vigencia_desde | DATE | - | NO | NO | - |
| vigencia_hasta | DATE | - | NO | NO | - |
| orden_visualizacion | INT | - | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_cntrlcnt_pk`: (codigo_banco)
- `idx_cntrlcnt_created_at`: (created_at)

#### CNTRLBRN
Descripcion: Archivo de Sucursales

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| codigo_banco | VARCHAR | 20 | SI | NO | - |
| codigo_sucursal | VARCHAR | 20 | SI | NO | - |
| descripcion | VARCHAR | 120 | NO | NO | - |
| valor_texto | VARCHAR | 50 | NO | NO | - |
| valor_numerico | DECIMAL | 18,2 | NO | NO | - |
| vigencia_desde | DATE | - | NO | NO | - |
| vigencia_hasta | DATE | - | NO | NO | - |
| orden_visualizacion | INT | - | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_cntrlbrn_pk`: (codigo_banco, codigo_sucursal)
- `idx_cntrlbrn_created_at`: (created_at)

#### CNTRLNUM
Descripcion: Control de Numeración Automática de Operaciones.

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| codigo_aplicacion | VARCHAR | 20 | SI | NO | - |
| tipo_cuenta | VARCHAR | 20 | SI | NO | - |
| descripcion | VARCHAR | 120 | NO | NO | - |
| valor_texto | VARCHAR | 50 | NO | NO | - |
| valor_numerico | DECIMAL | 18,2 | NO | NO | - |
| vigencia_desde | DATE | - | NO | NO | - |
| vigencia_hasta | DATE | - | NO | NO | - |
| orden_visualizacion | INT | - | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_cntrlnum_pk`: (codigo_aplicacion, tipo_cuenta)
- `idx_cntrlnum_created_at`: (created_at)

#### CNTRLTAX
Descripcion: Definiciones para el manejo de cobro de impuestos.

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| codigo_banco | VARCHAR | 20 | SI | NO | - |
| codigo_impuesto | VARCHAR | 20 | SI | NO | - |
| descripcion | VARCHAR | 120 | NO | NO | - |
| valor_texto | VARCHAR | 50 | NO | NO | - |
| valor_numerico | DECIMAL | 18,2 | NO | NO | - |
| vigencia_desde | DATE | - | NO | NO | - |
| vigencia_hasta | DATE | - | NO | NO | - |
| orden_visualizacion | INT | - | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_cntrltax_pk`: (codigo_banco, codigo_impuesto)
- `idx_cntrltax_created_at`: (created_at)

### 2. CLIENTES

#### CUMST
Descripcion: Archivo de Maestro de Clientes

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| id_cliente | VARCHAR | 30 | SI | NO | - |
| tipo_persona | VARCHAR | 20 | NO | NO | - |
| tipo_identificacion | VARCHAR | 20 | NO | NO | - |
| numero_identificacion | VARCHAR | 30 | NO | NO | - |
| nombres | VARCHAR | 80 | NO | NO | - |
| apellidos | VARCHAR | 80 | NO | NO | - |
| razon_social | VARCHAR | 80 | NO | NO | - |
| fecha_nacimiento | DATE | - | NO | NO | - |
| direccion | VARCHAR | 120 | NO | NO | - |
| email | VARCHAR | 80 | NO | NO | - |
| telefono | VARCHAR | 80 | NO | NO | - |
| pais_residencia | VARCHAR | 50 | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_cumst_pk`: (id_cliente)
- `idx_cumst_created_at`: (created_at)

#### CUMAD
Descripcion: Archivo de Direcciones de Correo y Beneficiarios de Operaciones/Clientes.

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| id_cliente_operacion | VARCHAR | 30 | SI | SI | CUMST.id_cliente |
| tipo_registro | VARCHAR | 20 | SI | NO | - |
| secuencia | INT | - | SI | NO | - |
| tipo_persona | VARCHAR | 20 | NO | NO | - |
| tipo_identificacion | VARCHAR | 20 | NO | NO | - |
| numero_identificacion | VARCHAR | 30 | NO | NO | - |
| nombres | VARCHAR | 80 | NO | NO | - |
| apellidos | VARCHAR | 80 | NO | NO | - |
| razon_social | VARCHAR | 80 | NO | NO | - |
| fecha_nacimiento | DATE | - | NO | NO | - |
| direccion | VARCHAR | 120 | NO | NO | - |
| email | VARCHAR | 80 | NO | NO | - |
| telefono | VARCHAR | 80 | NO | NO | - |
| pais_residencia | VARCHAR | 50 | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_cumad_pk`: (id_cliente_operacion, tipo_registro)
- `idx_cumad_created_at`: (created_at)

### 3. CUENTAS DE DETALLE

#### ACMST
Descripcion: Archivo Maestro de Cuentas de Detalle

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| id | BIGINT | - | SI | NO | - |
| fecha_apertura | DATE | - | NO | NO | - |
| fecha_ultima_transaccion | DATE | - | NO | NO | - |
| saldo_actual | DECIMAL | 18,2 | NO | NO | - |
| saldo_disponible | DECIMAL | 18,2 | NO | NO | - |
| limite_sobregiro | DECIMAL | 18,2 | NO | NO | - |
| estado_cuenta | VARCHAR | 20 | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_acmst_pk`: (id)
- `idx_acmst_created_at`: (created_at)

### 4. CONTABILIDAD

#### GLMST
Descripcion: Maestro de Cuentas Contables.

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| codigo_banco | VARCHAR | 20 | SI | NO | - |
| codigo_moneda | VARCHAR | 20 | SI | NO | - |
| cuenta_contable | VARCHAR | 24 | SI | NO | - |
| descripcion_cuenta | VARCHAR | 120 | NO | NO | - |
| naturaleza_cuenta | VARCHAR | 20 | NO | NO | - |
| nivel_cuenta | VARCHAR | 50 | NO | NO | - |
| saldo_actual | DECIMAL | 18,2 | NO | NO | - |
| fecha_proceso_sistema | TIMESTAMP | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_glmst_pk`: (codigo_banco, codigo_moneda)
- `idx_glmst_created_at`: (created_at)

#### INPUT
Descripcion: Archivo de Asientos Contables Aprobados (Archivos Derivados).

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| numero_del_lote | VARCHAR | 30 | SI | NO | - |
| secuencia_dentro_del_lote | VARCHAR | 50 | SI | NO | - |
| descripcion_cuenta | VARCHAR | 120 | NO | NO | - |
| naturaleza_cuenta | VARCHAR | 20 | NO | NO | - |
| nivel_cuenta | VARCHAR | 50 | NO | NO | - |
| saldo_actual | DECIMAL | 18,2 | NO | NO | - |
| fecha_proceso_sistema | TIMESTAMP | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_input_pk`: (numero_del_lote, secuencia_dentro_del_lote)
- `idx_input_created_at`: (created_at)

#### GLBLN
Descripcion: Balances Generales

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| codigo_banco | VARCHAR | 20 | SI | NO | - |
| codigo_sucursal | VARCHAR | 20 | SI | NO | - |
| codigo_moneda | VARCHAR | 20 | SI | NO | - |
| cuenta_contable | VARCHAR | 24 | SI | SI | GLMST.cuenta_contable |
| descripcion_cuenta | VARCHAR | 120 | NO | NO | - |
| naturaleza_cuenta | VARCHAR | 20 | NO | NO | - |
| nivel_cuenta | VARCHAR | 50 | NO | NO | - |
| saldo_actual | DECIMAL | 18,2 | NO | NO | - |
| fecha_proceso_sistema | TIMESTAMP | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_glbln_pk`: (codigo_banco, codigo_sucursal)
- `idx_glbln_created_at`: (created_at)

### 5. SEGURIDAD

#### USERS
Descripcion: Archivo de Autorizaciones por menús

| Campo | Tipo | Tamaño | PK | FK | Referencia |
|---|---|---:|:---:|:---:|---|
| codigo_usuario | VARCHAR | 20 | SI | NO | - |
| menu | VARCHAR | 20 | SI | NO | - |
| opcion | VARCHAR | 20 | SI | NO | - |
| rol | VARCHAR | 20 | NO | NO | - |
| nivel_autorizacion | INT | - | NO | NO | - |
| permite_consulta | BOOLEAN | - | NO | NO | - |
| permite_creacion | BOOLEAN | - | NO | NO | - |
| permite_actualizacion | BOOLEAN | - | NO | NO | - |
| permite_aprobacion | BOOLEAN | - | NO | NO | - |
| usuario_creacion | VARCHAR | 30 | NO | NO | - |
| usuario_actualizacion | VARCHAR | 30 | NO | NO | - |
| version_registro | INT | - | NO | NO | - |
| observaciones | VARCHAR | 120 | NO | NO | - |
| estado_registro | CHAR | 1 | NO | NO | - |
| created_at | TIMESTAMP | - | NO | NO | - |
| updated_at | TIMESTAMP | - | NO | NO | - |

Indices sugeridos:
- `idx_users_pk`: (codigo_usuario, menu)
- `idx_users_created_at`: (created_at)

### 1. ARCHIVOS COMUNES

### 2. CLIENTES

### 3. CUENTAS DE DETALLE

### 4. CONTABILIDAD

### 5. SEGURIDAD

## Diagrama entidad-relacion propuesto (vista general)
```mermaid
erDiagram
    CUMST ||--o{ CUMAD : relacion
    CUMST ||--o{ ACMST : relacion
    GLMST ||--o{ GLBLN : relacion
```

## Recomendaciones finales
- Validar con usuarios funcionales los campos nuevos por modulo antes de congelar DDL.
- En tablas historicas, evaluar particion por fecha para volumen alto.
- Definir catalogos maestros para campos `estado_*`, `tipo_*` y `canal_pago`.

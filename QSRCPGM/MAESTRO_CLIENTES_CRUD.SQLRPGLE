     **FREEFORM
     * ============================================================================
     * Módulo de Servicio: MAESTRO_CLIENTES_CRUD.SQLRPGLE
     * Sistema: TSTAMSTCLI
     * Descripción: Operaciones CRUD para la tabla MAESTRO_CLIENTES
     *              Sigue convenciones SOLID y reglas de arquitectura
     * ============================================================================
     * Autoria:
     *   Proyecto: Carga Masiva de Clientes
     *   Fecha: 2026-07-26
     * ============================================================================
     
     **FREE
     
     CTL-OPT DFTACTGRP(*NO)
             ACTGRP('MAESTRO_CLIENTES_CRUD')
             BNDDIR('QSys.Lib/QC2LE.BndDir')
             OPTION(*SRCSTMT:*NODEBUGIO);
     
     * ============================================================================
     * DEFINITIONS
     * ============================================================================
     
     DCL-DS dsCliente EXTNAME('TSTAMSTCLI') QUALIFIED INZ;
     END-DS;
     
     DCL-DS dsError QUALIFIED;
       errorCode       CHAR(5);
       errorMsg        VARCHAR(256);
       errorStatus     CHAR(1);  // 'S' = Éxito, 'E' = Error
     END-DS;
     
     DCL-DS dsInsertResult QUALIFIED;
       success         IND;
       lastID          INT(10:0);
       rowCount        INT(10:0);
       dsError         LIKEDS(dsError);
     END-DS;
     
     DCL-DS dsReadResult QUALIFIED;
       success         IND;
       rowCount        INT(10:0);
       cliente         LIKEDS(dsCliente);
       dsError         LIKEDS(dsError);
     END-DS;
     
     DCL-DS dsUpdateResult QUALIFIED;
       success         IND;
       rowCount        INT(10:0);
       dsError         LIKEDS(dsError);
     END-DS;
     
     DCL-DS dsDeleteResult QUALIFIED;
       success         IND;
       rowCount        INT(10:0);
       dsError         LIKEDS(dsError);
     END-DS;
     
     * ============================================================================
     * PROCEDURE: MAESTRO_CLIENTES_db_Insert
     * Responsabilidad: Insertar nuevo cliente en MAESTRO_CLIENTES
     * Parámetros: 
     *   pCliente (entrada) - Data structure con datos del cliente
     * Retorna: dsInsertResult con resultado de la operación
     * ============================================================================
     
     DCL-PROC MAESTRO_CLIENTES_db_Insert EXPORT;
       DCL-PI *N LIKEDS(dsInsertResult);
         pCliente LIKEDS(dsCliente);
       END-PI;
     
       DCL-DS lResult LIKEDS(dsInsertResult) INZ;
       DCL-S lLastID INT(10:0);
     
       // Validación de datos
       IF (pCliente.NOMCLIENTE = '' OR 
           pCliente.TIPCLIENTE NOT IN ('N', 'J') OR
           pCliente.CODGENERO NOT IN ('M', 'F'));
         lResult.success = *OFF;
         lResult.rowCount = 0;
         lResult.dsError.errorCode = 'VAL01';
         lResult.dsError.errorMsg = 'Validación fallida: Datos incompletos o inválidos';
         lResult.dsError.errorStatus = 'E';
         RETURN lResult;
       ENDIF;
     
       TRY;
         EXEC SQL
           INSERT INTO MAESTRO_CLIENTES
             (NOMCLIENTE, TIPCLIENTE, CODGENERO, FECNACIMIE)
           VALUES
             (:pCliente.NOMCLIENTE, :pCliente.TIPCLIENTE, 
              :pCliente.CODGENERO, :pCliente.FECNACIMIE)
           ;
         
         IF (SQLCODE = 0);
           lResult.success = *ON;
           lResult.rowCount = 1;
           lResult.dsError.errorStatus = 'S';
           lResult.dsError.errorMsg = 'Inserción exitosa';
         ELSE;
           lResult.success = *OFF;
           lResult.rowCount = 0;
           lResult.dsError.errorCode = %CHAR(SQLCODE);
           lResult.dsError.errorMsg = SQLERRMC;
           lResult.dsError.errorStatus = 'E';
         ENDIF;
       
       CATCH;
         lResult.success = *OFF;
         lResult.rowCount = 0;
         lResult.dsError.errorStatus = 'E';
         lResult.dsError.errorMsg = 'Error no controlado en INSERT';
       ENDTRY;
       
       RETURN lResult;
     END-PROC;
     
     * ============================================================================
     * PROCEDURE: MAESTRO_CLIENTES_db_Read
     * Responsabilidad: Consultar cliente por ID
     * Parámetros: 
     *   pClienteID (entrada) - ID del cliente a consultar
     * Retorna: dsReadResult con datos del cliente o error
     * ============================================================================
     
     DCL-PROC MAESTRO_CLIENTES_db_Read EXPORT;
       DCL-PI *N LIKEDS(dsReadResult);
         pClienteID INT(10:0);
       END-PI;
     
       DCL-DS lResult LIKEDS(dsReadResult) INZ;
     
       TRY;
         EXEC SQL
           SELECT *
             INTO :lResult.cliente
             FROM MAESTRO_CLIENTES
             WHERE IDCLIENTE = :pClienteID
           ;
         
         IF (SQLCODE = 0);
           lResult.success = *ON;
           lResult.rowCount = 1;
           lResult.dsError.errorStatus = 'S';
         ELSEIF (SQLCODE = 100);
           lResult.success = *OFF;
           lResult.rowCount = 0;
           lResult.dsError.errorCode = '100';
           lResult.dsError.errorMsg = 'Registro no encontrado';
           lResult.dsError.errorStatus = 'E';
         ELSE;
           lResult.success = *OFF;
           lResult.rowCount = 0;
           lResult.dsError.errorCode = %CHAR(SQLCODE);
           lResult.dsError.errorMsg = SQLERRMC;
           lResult.dsError.errorStatus = 'E';
         ENDIF;
       
       CATCH;
         lResult.success = *OFF;
         lResult.rowCount = 0;
         lResult.dsError.errorStatus = 'E';
         lResult.dsError.errorMsg = 'Error no controlado en SELECT';
       ENDTRY;
       
       RETURN lResult;
     END-PROC;
     
     * ============================================================================
     * PROCEDURE: MAESTRO_CLIENTES_db_Update
     * Responsabilidad: Actualizar cliente existente
     * Parámetros: 
     *   pCliente (entrada) - Data structure con ID y datos a actualizar
     * Retorna: dsUpdateResult con resultado de la operación
     * ============================================================================
     
     DCL-PROC MAESTRO_CLIENTES_db_Update EXPORT;
       DCL-PI *N LIKEDS(dsUpdateResult);
         pCliente LIKEDS(dsCliente);
       END-PI;
     
       DCL-DS lResult LIKEDS(dsUpdateResult) INZ;
     
       TRY;
         EXEC SQL
           UPDATE MAESTRO_CLIENTES
             SET NOMCLIENTE = :pCliente.NOMCLIENTE,
                 TIPCLIENTE = :pCliente.TIPCLIENTE,
                 CODGENERO = :pCliente.CODGENERO,
                 FECNACIMIE = :pCliente.FECNACIMIE
             WHERE IDCLIENTE = :pCliente.IDCLIENTE
           ;
         
         IF (SQLCODE = 0);
           lResult.success = *ON;
           lResult.rowCount = SQL%ROWCOUNT;
           lResult.dsError.errorStatus = 'S';
           lResult.dsError.errorMsg = 'Actualización exitosa';
         ELSE;
           lResult.success = *OFF;
           lResult.rowCount = 0;
           lResult.dsError.errorCode = %CHAR(SQLCODE);
           lResult.dsError.errorMsg = SQLERRMC;
           lResult.dsError.errorStatus = 'E';
         ENDIF;
       
       CATCH;
         lResult.success = *OFF;
         lResult.rowCount = 0;
         lResult.dsError.errorStatus = 'E';
         lResult.dsError.errorMsg = 'Error no controlado en UPDATE';
       ENDTRY;
       
       RETURN lResult;
     END-PROC;
     
     * ============================================================================
     * PROCEDURE: MAESTRO_CLIENTES_db_Delete
     * Responsabilidad: Eliminar cliente de la base de datos
     * Parámetros: 
     *   pClienteID (entrada) - ID del cliente a eliminar
     * Retorna: dsDeleteResult con resultado de la operación
     * ============================================================================
     
     DCL-PROC MAESTRO_CLIENTES_db_Delete EXPORT;
       DCL-PI *N LIKEDS(dsDeleteResult);
         pClienteID INT(10:0);
       END-PI;
     
       DCL-DS lResult LIKEDS(dsDeleteResult) INZ;
     
       TRY;
         EXEC SQL
           DELETE FROM MAESTRO_CLIENTES
             WHERE IDCLIENTE = :pClienteID
           ;
         
         IF (SQLCODE = 0);
           lResult.success = *ON;
           lResult.rowCount = SQL%ROWCOUNT;
           lResult.dsError.errorStatus = 'S';
           lResult.dsError.errorMsg = 'Eliminación exitosa';
         ELSE;
           lResult.success = *OFF;
           lResult.rowCount = 0;
           lResult.dsError.errorCode = %CHAR(SQLCODE);
           lResult.dsError.errorMsg = SQLERRMC;
           lResult.dsError.errorStatus = 'E';
         ENDIF;
       
       CATCH;
         lResult.success = *OFF;
         lResult.rowCount = 0;
         lResult.dsError.errorStatus = 'E';
         lResult.dsError.errorMsg = 'Error no controlado en DELETE';
       ENDTRY;
       
       RETURN lResult;
     END-PROC;

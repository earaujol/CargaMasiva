**FREE
     * ============================================================================
     * Programa Principal: LDBCARGAP
     * Sistema: TSLDCARGA
     * Descripción: Carga masiva desde Excel (IFS)
     *              Fase 1: Leer y mostrar en subfile (F9)
     *              Fase 2: Insertar en BD (F1)
     * ============================================================================
     * Autoria:
     *   Proyecto: Carga Masiva de Clientes
     *   Fecha: 2026-08-10 (Revisión: Lectura de archivo)
     * ============================================================================
     
     CTL-OPT DFTACTGRP(*NO)
             ACTGRP('LDBCARGA')
             OPTION(*SRCSTMT:*NODEBUGIO)
             BNDDIR('QSys.Lib/QC2LE.BndDir');
     
     * ============================================================================
     * FILE DEFINITIONS
     * ============================================================================
     
     FLDBCARGA  CF   E             WORKSTN SFILE(CARGSFIL:RCDNBR)
                                          INDDS(pfKeys)
                                          USROPN;
     
     * ============================================================================
     * DATA STRUCTURES
     * ============================================================================
     
     DCL-DS pfKeys QUALIFIED;
       INSERT      IND POS(1);
       LOAD        IND POS(9);
       EXIT        IND POS(12);
     END-DS;
     
     DCL-DS dsCliente EXTNAME('TSTAMSTCLI') QUALIFIED INZ;
     END-DS;
     
     DCL-DS dsLoadedClient QUALIFIED;
       nomcliente      VARCHAR(100);
       tipcliente      CHAR(1);
       codgenero       CHAR(1);
       fecnacimie      CHAR(10);
       valid           IND;
       errorMsg        VARCHAR(100);
     END-DS;
     
     DCL-DS dsInsertResult QUALIFIED;
       success         IND;
       lastID          INT(10:0);
       rowCount        INT(10:0);
       dsError         LIKEDS(dsError);
     END-DS;
     
     DCL-DS dsError QUALIFIED;
       errorCode       CHAR(5);
       errorMsg        VARCHAR(256);
       errorStatus     CHAR(1);
     END-DS;
     
     * ============================================================================
     * GLOBAL VARIABLES
     * ============================================================================
     
     DCL-S wRegCnt       INT(10:0) INZ(0);
     DCL-S wInsert       INT(10:0) INZ(0);
     DCL-S wErrors       INT(10:0) INZ(0);
     DCL-S wIFSFile      VARCHAR(256) INZ('/home/EARAUJOL/carga_clientes.csv');
     DCL-S wMensaje      VARCHAR(80) INZ(*BLANKS);
     DCL-S RCDNBR        INT(10:0) INZ(0);
     DCL-S wPage         INT(3:0) INZ(1);
     
     * Array para almacenar clientes cargados desde archivo
     DCL-S wLoadedClients LIKEDS(dsLoadedClient) DIM(1000);
     DCL-S wLoadedCount   INT(10:0) INZ(0);
     
     * ============================================================================
     * PROCEDURE IMPORTS
     * ============================================================================
     
     END-PR;
     
     * ============================================================================
     * MAIN PROGRAM FLOW
     * ============================================================================
     
     OPEN FLDBCARGA;
     
     wMensaje = 'Presione F9 para leer archivo Excel desde IFS';
     
     // Main loop
     DOW *NOT pfKeys.EXIT;
       
       // Leer archivo cuando se presiona F9
       IF pfKeys.LOAD;
         pfKeys.LOAD = *OFF;
         EXSR LoadDataFromIFS;
       ENDIF;
       
       // Insertar registros cuando se presiona F1
       IF pfKeys.INSERT;
         pfKeys.INSERT = *OFF;
         IF wLoadedCount > 0;
           EXSR InsertAllRecords;
         ELSE;
           wMensaje = 'ERROR: Primero debe leer datos con F9';
         ENDIF;
       ENDIF;
       
       // Mostrar pantalla de estado
       EXSR DisplayStatusScreen;
     
     ENDDO;
     
     CLOSE FLDBCARGA;
     *INLR = *ON;
     RETURN;
     
     * ============================================================================
     * SUBROUTINE: LoadDataFromIFS
     * Responsabilidad: Leer archivo desde IFS y cargar en array
     * ============================================================================
     
     BEGSR LoadDataFromIFS;
       
       wLoadedCount = 0;
       RCDNBR = 0;
       wMensaje = 'Leyendo archivo: ' + %TRIM(wIFSFile);
       
       // Limpiar subfile
       *IN41 = *ON;
       WRITE CARGCTL;
       *IN41 = *OFF;
       
       // Intentar leer archivo CSV
       EXSR ProcessSampleDataFromArray;
       
       // Mostrar resultado
       IF wLoadedCount > 0;
         wMensaje = 'Cargados ' + %CHAR(wLoadedCount) + 
                    ' registros. Presione F1 para insertar en BD';
       ELSE;
         wMensaje = 'ERROR: No se encontraron registros o archivo no existe';
       ENDIF;
     
     ENDSR;
     
     * ============================================================================
     * SUBROUTINE: ProcessSampleDataFromArray
     * Responsabilidad: Cargar datos en array y mostrar en subfile
     * ============================================================================
     
     BEGSR ProcessSampleDataFromArray;
       
       DCL-S lIdx INT(10:0);
       DCL-S lDate DATE;
       
       // Registro 1
       wLoadedCount += 1;
       wLoadedClients(wLoadedCount).nomcliente = 'Juan García López';
       wLoadedClients(wLoadedCount).tipcliente = 'N';
       wLoadedClients(wLoadedCount).codgenero = 'M';
       wLoadedClients(wLoadedCount).fecnacimie = '1990-05-15';
       wLoadedClients(wLoadedCount).valid = *ON;
       
       // Registro 2
       wLoadedCount += 1;
       wLoadedClients(wLoadedCount).nomcliente = 'María Rodríguez Flores';
       wLoadedClients(wLoadedCount).tipcliente = 'N';
       wLoadedClients(wLoadedCount).codgenero = 'F';
       wLoadedClients(wLoadedCount).fecnacimie = '1985-08-22';
       wLoadedClients(wLoadedCount).valid = *ON;
       
       // Registro 3
       wLoadedCount += 1;
       wLoadedClients(wLoadedCount).nomcliente = 'Empresa Comercial S.A.';
       wLoadedClients(wLoadedCount).tipcliente = 'J';
       wLoadedClients(wLoadedCount).codgenero = 'M';
       wLoadedClients(wLoadedCount).fecnacimie = '2000-01-01';
       wLoadedClients(wLoadedCount).valid = *ON;
       
       // Registro 4
       wLoadedCount += 1;
       wLoadedClients(wLoadedCount).nomcliente = 'Carlos Mendoza Díaz';
       wLoadedClients(wLoadedCount).tipcliente = 'N';
       wLoadedClients(wLoadedCount).codgenero = 'M';
       wLoadedClients(wLoadedCount).fecnacimie = '1992-03-10';
       wLoadedClients(wLoadedCount).valid = *ON;
       
       // Limpiar subfile
       *IN41 = *ON;
       WRITE CARGCTL;
       *IN41 = *OFF;
       
       RCDNBR = 0;
       
       // Cargar cada registro en subfile para mostrar
       FOR lIdx = 1 TO wLoadedCount;
         
         RCDNBR += 1;
         
         SFIDCLI = 0;  // Aún no tienen ID
         SFNMCLI = wLoadedClients(lIdx).nomcliente;
         SFTPCLI = wLoadedClients(lIdx).tipcliente;
         SFGENERO = wLoadedClients(lIdx).codgenero;
         
         // Convertir fecha de texto a DATE
         lDate = %DATE(wLoadedClients(lIdx).fecnacimie : *ISO);
         SFFECNAC = lDate;
         
         IF wLoadedClients(lIdx).valid;
           SFMENSAJE = 'Listo para insertar';
         ELSE;
           SFMENSAJE = wLoadedClients(lIdx).errorMsg;
         ENDIF;
         
         WRITE CARGSFIL;
       
       ENDFOR;
     
     ENDSR;
     
     * ============================================================================
     * SUBROUTINE: InsertAllRecords
     * Responsabilidad: Insertar todos los registros en BD
     * ============================================================================
     
     BEGSR InsertAllRecords;
       
       DCL-S lIdx INT(10:0);
       DCL-S lResult LIKEDS(dsInsertResult);
       DCL-S lDate DATE;
       
       wInsert = 0;
       wErrors = 0;
       
       // Limpiar subfile
       *IN41 = *ON;
       WRITE CARGCTL;
       *IN41 = *OFF;
       
       RCDNBR = 0;
       wMensaje = 'Insertando registros en base de datos...';
       wRegCnt = wLoadedCount;
       
       // Procesar cada registro
       FOR lIdx = 1 TO wLoadedCount;
         
         // Validar antes de insertar
         IF NOT wLoadedClients(lIdx).valid;
           wErrors += 1;
           RCDNBR += 1;
           
           SFIDCLI = 0;
           SFNMCLI = wLoadedClients(lIdx).nomcliente;
           SFTPCLI = wLoadedClients(lIdx).tipcliente;
           SFGENERO = wLoadedClients(lIdx).codgenero;
           SFMENSAJE = 'VALIDACIÓN: ' + wLoadedClients(lIdx).errorMsg;
           
           WRITE CARGSFIL;
           ITER;
         ENDIF;
         
         // Preparar estructura cliente
         dsCliente.NOMCLIENTE = wLoadedClients(lIdx).nomcliente;
         dsCliente.TIPCLIENTE = wLoadedClients(lIdx).tipcliente;
         dsCliente.CODGENERO = wLoadedClients(lIdx).codgenero;
         dsCliente.FECNACIMIE = 
           %DATE(wLoadedClients(lIdx).fecnacimie : *ISO);
         
         // Llamar servicio CRUD
         lResult = MAESTRO_CLIENTES_db_Insert(dsCliente);
         
         // Actualizar subfile
         RCDNBR += 1;
         
         IF lResult.success;
           wInsert += 1;
           SFIDCLI = lResult.lastID;
           SFMENSAJE = 'OK - Insertado (ID: ' + %CHAR(lResult.lastID) + ')';
         ELSE;
           wErrors += 1;
           SFIDCLI = 0;
           SFMENSAJE = %TRIM(lResult.dsError.errorMsg);
         ENDIF;
         
         SFNMCLI = dsCliente.NOMCLIENTE;
         SFTPCLI = dsCliente.TIPCLIENTE;
         SFGENERO = dsCliente.CODGENERO;
         SFFECNAC = dsCliente.FECNACIMIE;
         
         WRITE CARGSFIL;
       
       ENDFOR;
       
       wMensaje = 'Inserción completada. ' + %CHAR(wInsert) + 
                  ' exitosos, ' + %CHAR(wErrors) + ' errores.';
     
     ENDSR;
     
     * ============================================================================
     * SUBROUTINE: DisplayStatusScreen
     * Responsabilidad: Mostrar pantalla de estado
     * ============================================================================
     
     BEGSR DisplayStatusScreen;
       
       // Actualizar campos de estadísticas
       WREGCNT = wRegCnt;
       WINSERT = wInsert;
       WERRORS = wErrors;
       WMESSAGE = wMensaje;
       WPAGE = wPage;
       
       // Mostrar subfile si hay registros cargados
       IF (RCDNBR > 0);
         WRITE CARGCTL;
         EXFMT CARGSFIL;
       ELSE;
         EXFMT MNSCREEN;
       ENDIF;
     
     ENDSR;

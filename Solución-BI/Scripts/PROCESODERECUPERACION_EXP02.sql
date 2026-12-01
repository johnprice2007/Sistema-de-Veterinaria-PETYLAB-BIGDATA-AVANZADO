USE master;
GO

SET NOCOUNT ON;
SET IMPLICIT_TRANSACTIONS OFF;

DECLARE @escenario INT = 1;
DECLARE @repeticion INT;
DECLARE @cantidad INT;
DECLARE @codigo VARCHAR(10);
DECLARE @inicio DATETIME2(7);

DECLARE @delete_ms DECIMAL(18,3);
DECLARE @restore_ms DECIMAL(18,3);

DECLARE @eliminados INT;
DECLARE @restantes INT;
DECLARE @recuperados INT;
DECLARE @finales INT;
DECLARE @faltantes INT;
DECLARE @adicionales INT;

-- Verificar que la base experimental exista
IF DB_ID('PetYLab_BI_Recuperacion_21000') IS NULL
    THROW 50001, 'No existe la base experimental', 1;

IF @@TRANCOUNT <> 0
    THROW 50002, 'Existe una transaccion abierta', 1;

-- Verificar la base original
IF (SELECT COUNT(*)
    FROM PetYLab_BIII_21000.dbo.fac_atencion) <> 21000
    THROW 50003, 'Cantidad original incorrecta', 1;

IF (SELECT COUNT(DISTINCT id_atencion)
    FROM PetYLab_BIII_21000.dbo.fac_atencion) <> 21000
    THROW 50004, 'Identificadores incorrectos', 1;

-- Tabla para almacenar las mediciones
CREATE TABLE #Resultados (
    escenario VARCHAR(10),
    repeticion INT,
    tipo_ejecucion VARCHAR(20),
    delete_ms DECIMAL(18,3),
    restore_ms DECIMAL(18,3),
    eliminados INT,
    restantes INT,
    recuperados INT,
    finales INT,
    faltantes INT,
    adicionales INT,
    estado VARCHAR(20)
);

-- Configuracion de la restauracion
DECLARE @restore NVARCHAR(MAX) = N'
RESTORE DATABASE PetYLab_BI_Recuperacion_21000
FROM DISK =
N''C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\PETYLAB_Experimento_21k.bak''
WITH FILE = 1,

MOVE N''PetYLab_BIII_21000''
TO N''C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\PetYLab_BI_Recuperacion_21000.mdf'',

MOVE N''PetYLab_BIII_21000_log''
TO N''C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\PetYLab_BI_Recuperacion_21000_log.ldf'',

REPLACE, RECOVERY, CHECKSUM;
';

BEGIN TRY

    -- Restauracion inicial (no medida)
    EXEC sys.sp_executesql @restore;

    -- Verificar igualdad inicial
    IF EXISTS (
        SELECT *
        FROM PetYLab_BIII_21000.dbo.fac_atencion
        EXCEPT
        SELECT *
        FROM PetYLab_BI_Recuperacion_21000.dbo.fac_atencion
    )
    OR EXISTS (
        SELECT *
        FROM PetYLab_BI_Recuperacion_21000.dbo.fac_atencion
        EXCEPT
        SELECT *
        FROM PetYLab_BIII_21000.dbo.fac_atencion
    )
        THROW 50005, 'Copia inicial incorrecta', 1;

    -- Ejecutar los tres escenarios
    WHILE @escenario <= 3
    BEGIN

        SET @codigo = CASE @escenario
            WHEN 1 THEN 'ESC-R01'
            WHEN 2 THEN 'ESC-R02'
            WHEN 3 THEN 'ESC-R03'
        END;

        SET @cantidad = CASE @escenario
            WHEN 1 THEN 2100
            WHEN 2 THEN 6300
            WHEN 3 THEN 10500
        END;

        SET @repeticion = 0;

        WHILE @repeticion <= 3
        BEGIN

            IF (
                SELECT COUNT(*)
                FROM PetYLab_BI_Recuperacion_21000.dbo.fac_atencion
            ) <> 21000
                THROW 50006, 'Volumen inicial incorrecto', 1;

            -- Medir tiempo de eliminacion
            SET @inicio = SYSDATETIME();

            DELETE FROM
                PetYLab_BI_Recuperacion_21000.dbo.fac_atencion
            WHERE id_atencion IN (
                SELECT TOP (@cantidad) id_atencion
                FROM PetYLab_BI_Recuperacion_21000.dbo.fac_atencion
                ORDER BY id_atencion
            );

            SET @eliminados = @@ROWCOUNT;

            SET @delete_ms = DATEDIFF_BIG(
                MICROSECOND, @inicio, SYSDATETIME()
            ) / 1000.0;

            SELECT @restantes = COUNT(*)
            FROM PetYLab_BI_Recuperacion_21000.dbo.fac_atencion;

            -- Medir tiempo de recuperacion
            SET @inicio = SYSDATETIME();

            EXEC sys.sp_executesql @restore;

            SET @restore_ms = DATEDIFF_BIG(
                MICROSECOND, @inicio, SYSDATETIME()
            ) / 1000.0;

            -- Verificar registros recuperados
            SELECT @finales = COUNT(*)
            FROM PetYLab_BI_Recuperacion_21000.dbo.fac_atencion;

            SET @recuperados = @finales - @restantes;

            -- Validar integridad
            SELECT @faltantes = COUNT(*)
            FROM (
                SELECT *
                FROM PetYLab_BIII_21000.dbo.fac_atencion

                EXCEPT

                SELECT *
                FROM PetYLab_BI_Recuperacion_21000.dbo.fac_atencion
            ) AS diferencias;

            SELECT @adicionales = COUNT(*)
            FROM (
                SELECT *
                FROM PetYLab_BI_Recuperacion_21000.dbo.fac_atencion

                EXCEPT

                SELECT *
                FROM PetYLab_BIII_21000.dbo.fac_atencion
            ) AS diferencias;

            -- Registrar medicion
            INSERT INTO #Resultados
            VALUES (
                @codigo,
                @repeticion,

                CASE WHEN @repeticion = 0
                    THEN 'Calentamiento'
                    ELSE 'Medicion'
                END,

                @delete_ms,
                @restore_ms,
                @eliminados,
                @restantes,
                @recuperados,
                @finales,
                @faltantes,
                @adicionales,

                CASE
                    WHEN @eliminados = @cantidad
                     AND @restantes = 21000 - @cantidad
                     AND @recuperados = @cantidad
                     AND @finales = 21000
                     AND @faltantes = 0
                     AND @adicionales = 0
                    THEN 'EXITOSO'
                    ELSE 'FALLIDO'
                END
            );

            IF EXISTS (
                SELECT 1 FROM #Resultados
                WHERE estado = 'FALLIDO'
            )
                THROW 50007, 'Error de integridad', 1;

            SET @repeticion += 1;

        END;

        SET @escenario += 1;

    END;

END TRY
BEGIN CATCH
    SELECT * FROM #Resultados;
    THROW;
END CATCH;

SELECT *
FROM #Resultados
ORDER BY escenario, repeticion;
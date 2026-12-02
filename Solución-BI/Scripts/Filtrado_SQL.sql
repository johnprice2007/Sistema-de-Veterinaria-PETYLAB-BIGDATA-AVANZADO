-- PETYLAB | I04 / OP-04 | EXP-01
-- Requiere las tres tablas STG previamente importadas.
-- Para el plan real activar Ctrl+M y ejecutar la consulta final por separado.

USE PetYLab_RPUEBA;
GO
SELECT DB_NAME() AS Base_de_datos;
SELECT TABLE_SCHEMA, TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_TYPE = 'BASE TABLE';
SELECT TABLE_NAME FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_NAME LIKE 'STG_REG%';

SELECT t.name AS Tabla, SUM(p.rows) AS Total_Registros
FROM sys.tables t
INNER JOIN sys.partitions p ON t.object_id = p.object_id
WHERE p.index_id IN (0, 1)
GROUP BY t.name ORDER BY t.name;
EXEC sp_help 'dbo.dim_mascota';
EXEC sp_help 'dbo.fac_atencion';

SELECT COUNT(*) AS Total_Registros FROM dbo.[STG_REGISTRO$];
SELECT ESPECIE, COUNT(*) AS Cantidad
FROM dbo.[STG_REGISTRO$] GROUP BY ESPECIE;

-- Después de importar las dos tablas menores:
SELECT 2100 AS Volumen, COUNT(*) AS Total_Registros,
 SUM(CASE WHEN ESPECIE = 'Canino' THEN 1 ELSE 0 END)
 AS Registros_Filtrados FROM dbo.STG_REGISTRO_2100
UNION ALL
SELECT 21000, COUNT(*),
 SUM(CASE WHEN ESPECIE = 'Canino' THEN 1 ELSE 0 END)
FROM dbo.STG_REGISTRO_21000
UNION ALL
SELECT 210000, COUNT(*),
 SUM(CASE WHEN ESPECIE = 'Canino' THEN 1 ELSE 0 END)
FROM dbo.[STG_REGISTRO$];
GO

USE PetYLab_RPUEBA;
GO
-- Calentamiento (no se mide)
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.STG_REGISTRO_2100 WHERE ESPECIE = 'Canino';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.STG_REGISTRO_21000 WHERE ESPECIE = 'Canino';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.[STG_REGISTRO$] WHERE ESPECIE = 'Canino';

SET STATISTICS TIME ON;
SET STATISTICS IO ON;
PRINT 'ESCENARIO 1 - REPETICION 1';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.STG_REGISTRO_2100 WHERE ESPECIE = 'Canino';
PRINT 'ESCENARIO 1 - REPETICION 2';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.STG_REGISTRO_2100 WHERE ESPECIE = 'Canino';
PRINT 'ESCENARIO 1 - REPETICION 3';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.STG_REGISTRO_2100 WHERE ESPECIE = 'Canino';
PRINT 'ESCENARIO 2 - REPETICION 1';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.STG_REGISTRO_21000 WHERE ESPECIE = 'Canino';
PRINT 'ESCENARIO 2 - REPETICION 2';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.STG_REGISTRO_21000 WHERE ESPECIE = 'Canino';
PRINT 'ESCENARIO 2 - REPETICION 3';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.STG_REGISTRO_21000 WHERE ESPECIE = 'Canino';
PRINT 'ESCENARIO 3 - REPETICION 1';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.[STG_REGISTRO$] WHERE ESPECIE = 'Canino';
PRINT 'ESCENARIO 3 - REPETICION 2';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.[STG_REGISTRO$] WHERE ESPECIE = 'Canino';
PRINT 'ESCENARIO 3 - REPETICION 3';
SELECT COUNT(*) AS Registros_Filtrados
FROM dbo.[STG_REGISTRO$] WHERE ESPECIE = 'Canino';
SET STATISTICS TIME OFF;
SET STATISTICS IO OFF;
GO

USE PetYLab_RPUEBA;
GO
DECLARE @Resultados TABLE (
    Volumen INT, Repeticion INT,
    Registros_filtrados INT, Tiempo_ms FLOAT
);
DECLARE @Inicio DATETIME2;
DECLARE @Cantidad INT;
DECLARE @Tiempo FLOAT;
DECLARE @i INT = 1;
WHILE @i <= 3
BEGIN
    SET @Inicio = SYSDATETIME();
    SELECT @Cantidad = COUNT(*) FROM dbo.STG_REGISTRO_2100
    WHERE ESPECIE = 'Canino';
    SET @Tiempo = DATEDIFF_BIG(MICROSECOND, @Inicio,
        SYSDATETIME()) / 1000.0;
    INSERT INTO @Resultados VALUES (2100, @i, @Cantidad, @Tiempo);

    SET @Inicio = SYSDATETIME();
    SELECT @Cantidad = COUNT(*) FROM dbo.STG_REGISTRO_21000
    WHERE ESPECIE = 'Canino';
    SET @Tiempo = DATEDIFF_BIG(MICROSECOND, @Inicio,
        SYSDATETIME()) / 1000.0;
    INSERT INTO @Resultados VALUES (21000, @i, @Cantidad, @Tiempo);

    SET @Inicio = SYSDATETIME();
    SELECT @Cantidad = COUNT(*) FROM dbo.[STG_REGISTRO$]
    WHERE ESPECIE = 'Canino';
    SET @Tiempo = DATEDIFF_BIG(MICROSECOND, @Inicio,
        SYSDATETIME()) / 1000.0;
    INSERT INTO @Resultados VALUES (210000, @i, @Cantidad, @Tiempo);
    SET @i = @i + 1;
END;
-- Continuación del lote A.3
SELECT * FROM @Resultados ORDER BY Volumen, Repeticion;
SELECT Volumen,
    MIN(Registros_filtrados) AS Registros_filtrados,
    ROUND(AVG(Tiempo_ms), 4) AS Promedio_ms,
    ROUND(MIN(Tiempo_ms), 4) AS Minimo_ms,
    ROUND(MAX(Tiempo_ms), 4) AS Maximo_ms,
    ROUND(STDEV(Tiempo_ms), 4) AS Desviacion_estandar,
    ROUND(Volumen * 1000.0 /
        NULLIF(AVG(Tiempo_ms), 0), 2) AS Throughput
FROM @Resultados GROUP BY Volumen ORDER BY Volumen;
GO

-- Plan de ejecución real (Ctrl + M)
SELECT COUNT(*) AS Registros_filtrados
FROM dbo.[STG_REGISTRO$]
WHERE ESPECIE = 'Canino';

-- Configuración técnica
SELECT @@VERSION AS Version_SQL_Server;
SELECT cpu_count AS Procesadores,
    physical_memory_kb / 1024 AS Memoria_RAM_MB
FROM sys.dm_os_sys_info;

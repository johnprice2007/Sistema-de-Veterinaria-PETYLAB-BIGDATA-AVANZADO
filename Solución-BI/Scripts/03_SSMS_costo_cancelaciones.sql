SELECT
    'ESC-01' AS Escenario,
    COUNT(*) AS TotalAtenciones,
    SUM(costo) AS CostoTotal,
    CAST(AVG(costo) AS DECIMAL(18,4)) AS CostoPromedio,
    SUM(CASE WHEN id_estado = 3 THEN 1 ELSE 0 END) AS CitasCanceladas,
    CAST(
        100.0 * SUM(CASE WHEN id_estado = 3 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(18,4)
    ) AS PorcentajeCancelacion
FROM PetYLab_BII.dbo.fac_atencion

UNION ALL

SELECT
    'ESC-02',
    COUNT(*),
    SUM(costo),
    CAST(AVG(costo) AS DECIMAL(18,4)),
    SUM(CASE WHEN id_estado = 3 THEN 1 ELSE 0 END),
    CAST(
        100.0 * SUM(CASE WHEN id_estado = 3 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(18,4)
    )
FROM PetYLab_BIII.dbo.fac_atencion

UNION ALL

SELECT
    'ESC-03',
    COUNT(*),
    SUM(costo),
    CAST(AVG(costo) AS DECIMAL(18,4)),
    SUM(CASE WHEN id_estado = 3 THEN 1 ELSE 0 END),
    CAST(
        100.0 * SUM(CASE WHEN id_estado = 3 THEN 1 ELSE 0 END)
        / COUNT(*) AS DECIMAL(18,4)
    )
FROM PetYLab_BIIII.dbo.fac_atencion;

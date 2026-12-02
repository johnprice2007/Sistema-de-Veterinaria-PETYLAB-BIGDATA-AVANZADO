SELECT
    'ESC-01' AS Escenario,
    COUNT(*) AS TotalAtenciones,
    CAST(
        AVG(CAST(DATEDIFF(MINUTE, hora_inicio, hora_fin) AS DECIMAL(10,2)))
        AS DECIMAL(10,4)
    ) AS DuracionPromedioMinutos
FROM PetYLab_BII.dbo.fac_atencion

UNION ALL

SELECT
    'ESC-02',
    COUNT(*),
    CAST(
        AVG(CAST(DATEDIFF(MINUTE, hora_inicio, hora_fin) AS DECIMAL(10,2)))
        AS DECIMAL(10,4)
    )
FROM PetYLab_BIII.dbo.fac_atencion

UNION ALL

SELECT
    'ESC-03',
    COUNT(*),
    CAST(
        AVG(CAST(DATEDIFF(MINUTE, hora_inicio, hora_fin) AS DECIMAL(10,2)))
        AS DECIMAL(10,4)
    )
FROM PetYLab_BIIII.dbo.fac_atencion

ORDER BY Escenario;

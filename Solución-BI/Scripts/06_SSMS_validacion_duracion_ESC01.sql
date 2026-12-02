WITH Comparacion AS (
    SELECT
        s.ID_ATENCION AS ID_STAGING,
        s.ATENCION_MINUTOS,
        f.id_atencion AS ID_FACT,
        CASE
            WHEN f.id_atencion IS NOT NULL
            THEN DATEDIFF(MINUTE, f.hora_inicio, f.hora_fin)
        END AS DuracionCalculada
    FROM PetYLab_BII.dbo.STG_REGISTRO$ s
    LEFT JOIN PetYLab_BII.dbo.fac_atencion f
        ON TRY_CONVERT(INT, s.ID_ATENCION) = f.id_atencion
)
SELECT
    COUNT(*) AS TotalStaging,
    SUM(CASE WHEN ID_FACT IS NOT NULL THEN 1 ELSE 0 END) AS RegistrosCoincidentes,
    SUM(CASE WHEN ID_FACT IS NULL THEN 1 ELSE 0 END) AS RegistrosSinCoincidencia,
    SUM(CASE
        WHEN ID_FACT IS NOT NULL
         AND ATENCION_MINUTOS = DuracionCalculada
        THEN 1 ELSE 0
    END) AS DuracionesCoincidentes,
    SUM(CASE
        WHEN ID_FACT IS NOT NULL
         AND (
             ATENCION_MINUTOS <> DuracionCalculada
             OR ATENCION_MINUTOS IS NULL
             OR DuracionCalculada IS NULL
         )
        THEN 1 ELSE 0
    END) AS DuracionesDiferentes
FROM Comparacion;

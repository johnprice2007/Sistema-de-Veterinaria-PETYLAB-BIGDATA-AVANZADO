USE PetYLab_BI;
GO
/* ESC-03: 320,000 registros. Carga previamente el Excel de este volumen con
   el mismo flujo de importación y ETL del experimento de referencia. */
SET NOCOUNT ON;
SELECT COUNT(*) AS RegistrosCargados FROM dbo.fac_atencion;
SET STATISTICS TIME ON;
-- Calentamiento (no registrar)
SELECT t.periodo, s.nomServicio, COUNT(a.id_atencion) AS TotalCitas
FROM fac_atencion a
JOIN dim_tiempo t ON t.fecha = a.fecha
JOIN dim_servicio s ON s.id_servicio = a.id_servicio
GROUP BY t.periodo, s.nomServicio ORDER BY t.periodo, s.nomServicio;
-- T1
SELECT t.periodo, s.nomServicio, COUNT(a.id_atencion) AS TotalCitas
FROM fac_atencion a
JOIN dim_tiempo t ON t.fecha = a.fecha
JOIN dim_servicio s ON s.id_servicio = a.id_servicio
GROUP BY t.periodo, s.nomServicio ORDER BY t.periodo, s.nomServicio;
-- T2
SELECT t.periodo, s.nomServicio, COUNT(a.id_atencion) AS TotalCitas
FROM fac_atencion a
JOIN dim_tiempo t ON t.fecha = a.fecha
JOIN dim_servicio s ON s.id_servicio = a.id_servicio
GROUP BY t.periodo, s.nomServicio ORDER BY t.periodo, s.nomServicio;
-- T3
SELECT t.periodo, s.nomServicio, COUNT(a.id_atencion) AS TotalCitas
FROM fac_atencion a
JOIN dim_tiempo t ON t.fecha = a.fecha
JOIN dim_servicio s ON s.id_servicio = a.id_servicio
GROUP BY t.periodo, s.nomServicio ORDER BY t.periodo, s.nomServicio;
SET STATISTICS TIME OFF;
GO

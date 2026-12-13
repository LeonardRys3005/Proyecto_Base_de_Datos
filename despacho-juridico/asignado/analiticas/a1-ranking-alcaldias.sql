-- Pregunta: ¿Cómo se ordenan las alcaldías por consumo total de agua en cada bimestre?
-- Funciones de ventana: RANK() con PARTITION BY bimestre sobre una agregación.
WITH por_alcaldia AS (
  SELECT t.bimestre, u.alcaldia, SUM(f.consumo_total) AS consumo
    FROM fact_consumo_agua f
    JOIN dim_tiempo t    ON t.id_tiempo = f.id_tiempo
    JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion
   GROUP BY t.bimestre, u.alcaldia)
SELECT bimestre, alcaldia, ROUND(consumo, 2) AS consumo,
       RANK() OVER (PARTITION BY bimestre ORDER BY consumo DESC) AS posicion
  FROM por_alcaldia
 ORDER BY bimestre, posicion
 LIMIT 12;

-- Pregunta: ¿Cuánto cambió el consumo de cada alcaldía de un bimestre al siguiente (en %)?
-- Funciones de ventana: LAG() sobre una serie por alcaldía.
WITH por_alcaldia AS (
  SELECT u.alcaldia, t.bimestre, SUM(f.consumo_total) AS consumo
    FROM fact_consumo_agua f
    JOIN dim_tiempo t    ON t.id_tiempo = f.id_tiempo
    JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion
   GROUP BY u.alcaldia, t.bimestre)
SELECT alcaldia, bimestre, ROUND(consumo, 2) AS consumo,
       ROUND(100 * (consumo - LAG(consumo) OVER w) / NULLIF(LAG(consumo) OVER w, 0), 1) AS variacion_pct
  FROM por_alcaldia
WINDOW w AS (PARTITION BY alcaldia ORDER BY bimestre)
 ORDER BY alcaldia, bimestre
 LIMIT 12;

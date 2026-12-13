-- Pregunta: ¿Cuáles son las 3 colonias que más consumen en cada una de las 3 alcaldías de mayor consumo,
--           y qué porcentaje de su alcaldía representan?
-- Funciones de ventana: ROW_NUMBER() y SUM() OVER (PARTITION BY alcaldia).
WITH por_colonia AS (
  SELECT u.alcaldia, u.colonia, SUM(f.consumo_total) AS consumo
    FROM fact_consumo_agua f JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion
   GROUP BY u.alcaldia, u.colonia),
ranq AS (
  SELECT alcaldia, colonia, consumo,
         ROW_NUMBER() OVER (PARTITION BY alcaldia ORDER BY consumo DESC) AS lugar,
         100 * consumo / SUM(consumo) OVER (PARTITION BY alcaldia) AS pct_alcaldia,
         SUM(consumo) OVER (PARTITION BY alcaldia) AS total_alcaldia
    FROM por_colonia)
SELECT alcaldia, lugar, colonia, ROUND(consumo, 2) AS consumo, ROUND(pct_alcaldia, 1) AS pct_alcaldia
  FROM ranq
 WHERE lugar <= 3
   AND alcaldia IN (SELECT alcaldia FROM ranq GROUP BY alcaldia, total_alcaldia ORDER BY total_alcaldia DESC LIMIT 3)
 ORDER BY total_alcaldia DESC, lugar;

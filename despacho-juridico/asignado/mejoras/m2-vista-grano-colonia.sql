-- Mejora 2. Limitación (hallazgo de granularidad): 70,886 hechos pero solo 10,641 combinaciones
-- (fecha, colonia, índice); contar filas NO cuenta colonias y UNIQUE(id_tiempo,id_ubicacion,id_indice_des) falla.
-- Cambio: vista v_consumo_colonia_bimestre con UNA fila por (fecha, colonia, índice) que suma los totales.
-- (Los promedios no se suman: se omiten porque no se conoce el peso de cada renglón.)
-- Prueba: antes/después de COUNT(*) y de la suma total; la suma debe ser idéntica.
\set VERBOSITY terse
\echo '== ANTES (sobre la tabla de hechos)'
SELECT count(*) AS filas,
       count(DISTINCT (id_tiempo,id_ubicacion,id_indice_des)) AS combinaciones,
       round(sum(consumo_total),2) AS suma_total
  FROM fact_consumo_agua;
\echo '== CAMBIO'
CREATE OR REPLACE VIEW v_consumo_colonia_bimestre AS
SELECT f.id_tiempo, t.fecha, t.bimestre, f.id_ubicacion, u.alcaldia, u.colonia, f.id_indice_des,
       SUM(f.consumo_total)         AS consumo_total,
       SUM(f.consumo_total_dom)     AS consumo_total_dom,
       SUM(f.consumo_total_no_dom)  AS consumo_total_no_dom,
       SUM(f.consumo_total_mixto)   AS consumo_total_mixto,
       COUNT(*)                     AS renglones_origen
  FROM fact_consumo_agua f
  JOIN dim_tiempo t    ON t.id_tiempo = f.id_tiempo
  JOIN dim_ubicacion u ON u.id_ubicacion = f.id_ubicacion
 GROUP BY f.id_tiempo, t.fecha, t.bimestre, f.id_ubicacion, u.alcaldia, u.colonia, f.id_indice_des;
\echo '== DESPUÉS (sobre la vista)'
SELECT count(*) AS filas,
       count(DISTINCT (id_tiempo,id_ubicacion,id_indice_des)) AS combinaciones,
       round(sum(consumo_total),2) AS suma_total,
       max(renglones_origen) AS max_renglones_colapsados
  FROM v_consumo_colonia_bimestre;
\echo '== Comprobación: la vista es única por (fecha, colonia, índice) y la suma coincide'
SELECT (SELECT count(*) FROM v_consumo_colonia_bimestre) =
       (SELECT count(DISTINCT (id_tiempo,id_ubicacion,id_indice_des)) FROM fact_consumo_agua) AS mismo_grano,
       (SELECT round(sum(consumo_total),2) FROM v_consumo_colonia_bimestre) =
       (SELECT round(sum(consumo_total),2) FROM fact_consumo_agua) AS misma_suma;
\echo '== Uso: colonias distintas con consumo en el bimestre 1 (antes COUNT(*) sobrecontaba)'
SELECT (SELECT count(*) FROM fact_consumo_agua f JOIN dim_tiempo t USING(id_tiempo) WHERE t.bimestre=1) AS filas_hechos_b1,
       (SELECT count(DISTINCT id_ubicacion) FROM v_consumo_colonia_bimestre WHERE bimestre=1) AS colonias_b1;

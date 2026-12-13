-- Mejora 1. Limitación: el almacén acepta valores imposibles (consumo negativo, bimestre 9, mes 13).
-- Cambio: CHECK de dominio sobre fact_consumo_agua y dim_tiempo.
-- Prueba: ANTES se inserta un hecho con consumo negativo y se acepta; DESPUÉS se rechaza. Los datos existentes no cambian.
\set VERBOSITY terse
\set ON_ERROR_STOP off
\echo '== ANTES: filas =' 
SELECT count(*) AS hechos FROM fact_consumo_agua;
BEGIN;
INSERT INTO fact_consumo_agua (id_tiempo,id_ubicacion,id_indice_des,consumo_total)
  SELECT min(id_tiempo),min(id_ubicacion),1,-999 FROM dim_tiempo, dim_ubicacion;
\echo '   ^ ANTES: el INSERT con consumo_total = -999 se ACEPTO (se revierte a continuación)'
ROLLBACK;
BEGIN;
INSERT INTO dim_tiempo (fecha,anio,mes,dia,bimestre) VALUES ('2030-01-01',2030,13,1,9);
\echo '   ^ ANTES: el INSERT con mes=13 y bimestre=9 se ACEPTO (se revierte)'
ROLLBACK;

\echo '== CAMBIO'
\set ON_ERROR_STOP on
ALTER TABLE fact_consumo_agua
  ADD CONSTRAINT ck_consumo_no_negativo CHECK (
    consumo_total >= 0 AND consumo_total_dom >= 0 AND consumo_total_no_dom >= 0 AND consumo_total_mixto >= 0);
ALTER TABLE dim_tiempo
  ADD CONSTRAINT ck_mes CHECK (mes BETWEEN 1 AND 12),
  ADD CONSTRAINT ck_bimestre CHECK (bimestre BETWEEN 1 AND 6),
  ADD CONSTRAINT ck_bimestre_coherente CHECK (bimestre = (mes + 1) / 2);
\set ON_ERROR_STOP off

\echo '== DESPUÉS'
BEGIN;
INSERT INTO fact_consumo_agua (id_tiempo,id_ubicacion,id_indice_des,consumo_total)
  SELECT min(id_tiempo),min(id_ubicacion),1,-999 FROM dim_tiempo, dim_ubicacion;
ROLLBACK;
BEGIN;
INSERT INTO dim_tiempo (fecha,anio,mes,dia,bimestre) VALUES ('2030-01-01',2030,13,1,9);
ROLLBACK;
\echo '   ^ DESPUÉS: ambos INSERT deben mostrar ERROR (violates check constraint)'
SELECT count(*) AS hechos_sin_cambio FROM fact_consumo_agua;

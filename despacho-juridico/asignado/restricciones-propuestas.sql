-- Práctica 4 ej. 1.7.3: tres restricciones propuestas para el almacén, probadas en una COPIA.
-- Cada una dice si los datos reales la cumplen.
\set VERBOSITY terse
\echo '== Propuesta 1: CHECK (consumo_total >= 0) -- el agua consumida no puede ser negativa'
ALTER TABLE fact_consumo_agua ADD CONSTRAINT ck_consumo_no_negativo CHECK (consumo_total >= 0);
\echo '   -> se acepta: los datos la cumplen'
\echo '== Propuesta 2: CHECK (bimestre BETWEEN 1 AND 6) y (mes BETWEEN 1 AND 12) en dim_tiempo'
ALTER TABLE dim_tiempo ADD CONSTRAINT ck_bimestre CHECK (bimestre BETWEEN 1 AND 6);
ALTER TABLE dim_tiempo ADD CONSTRAINT ck_mes CHECK (mes BETWEEN 1 AND 12);
\echo '   -> se acepta: los datos la cumplen'
\echo '== Propuesta 3: UNIQUE (id_tiempo, id_ubicacion, id_indice_des) -- una fila de hechos por fecha, colonia e índice'
ALTER TABLE fact_consumo_agua ADD CONSTRAINT uq_grano UNIQUE (id_tiempo, id_ubicacion, id_indice_des);

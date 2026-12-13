-- Práctica 9-12, ejercicio 3.3: EXPLAIN ANALYZE con y sin índice sobre >= 100,000 renglones.
-- DESTRUCTIVO: crea una tabla de 200,000 renglones; correr sobre la copia de pruebas.
\set ON_ERROR_STOP on
\timing off

\echo '== Escenario: bitácora de consultas al expediente electrónico (200,000 renglones)'
DROP TABLE IF EXISTS consulta_expediente;
CREATE TABLE consulta_expediente (
    id_consulta BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    id_asunto   INTEGER NOT NULL REFERENCES asunto (id_asunto),
    cedula      VARCHAR(8) NOT NULL REFERENCES abogado (cedula),
    momento     TIMESTAMP NOT NULL
);
INSERT INTO consulta_expediente (id_asunto, cedula, momento)
SELECT 1 + (g * 7919) % 260,
       (SELECT cedula FROM abogado ORDER BY cedula OFFSET (g * 31) % 40 LIMIT 1),
       TIMESTAMP '2024-01-01' + (g % 1000) * INTERVAL '1 day' + (g % 86400) * INTERVAL '1 second'
  FROM generate_series(1, 200000) AS g;
ANALYZE consulta_expediente;
SELECT count(*) AS renglones FROM consulta_expediente;

\echo ''
\echo '== Consulta: consultas de un abogado en marzo de 2025'
\echo '== SIN índice (solo la clave primaria, que no ayuda a esta búsqueda)'
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF, SUMMARY ON)
SELECT count(*) FROM consulta_expediente
 WHERE cedula = (SELECT cedula FROM abogado ORDER BY cedula LIMIT 1)
   AND momento >= TIMESTAMP '2025-03-01' AND momento < TIMESTAMP '2025-04-01';

CREATE INDEX ix_consulta_cedula_momento ON consulta_expediente (cedula, momento);
ANALYZE consulta_expediente;

\echo ''
\echo '== CON índice compuesto (cedula, momento)'
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF, SUMMARY ON)
SELECT count(*) FROM consulta_expediente
 WHERE cedula = (SELECT cedula FROM abogado ORDER BY cedula LIMIT 1)
   AND momento >= TIMESTAMP '2025-03-01' AND momento < TIMESTAMP '2025-04-01';

\echo ''
\echo '== Un caso donde el índice NO se usa: consulta poco selectiva (casi todo el rango)'
EXPLAIN (ANALYZE, BUFFERS, COSTS OFF, TIMING OFF, SUMMARY ON)
SELECT count(*) FROM consulta_expediente WHERE momento >= TIMESTAMP '2024-01-01';

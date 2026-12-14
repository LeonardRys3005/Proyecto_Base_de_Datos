-- Mejora 3. Limitación: quien consulta el almacén (y el sitio del artículo) usa un rol con permisos de escritura;
-- un DELETE/UPDATE accidental destruye hechos.
-- Cambio: rol dw_lectura (solo SELECT en tablas y vistas). La contraseña llega como variable: -v lectura_pass=...
-- Prueba: ANTES el propietario borra (se revierte); DESPUÉS dw_lectura puede SELECT y NO puede DELETE/UPDATE/INSERT.
\set VERBOSITY terse
\echo '== ANTES: el rol actual puede borrar'
BEGIN; DELETE FROM dim_indice_des WHERE id_indice_des = -1; \echo '   ^ DELETE aceptado (0 filas, pero sin error de permisos)'
ROLLBACK;
\echo '== CAMBIO'
DROP ROLE IF EXISTS dw_lectura;  -- (idempotente; falla si tiene objetos: no ocurre aquí)
CREATE ROLE dw_lectura LOGIN PASSWORD :'lectura_pass';
GRANT CONNECT ON DATABASE :"dbname" TO dw_lectura;
GRANT USAGE ON SCHEMA public TO dw_lectura;
GRANT SELECT ON ALL TABLES IN SCHEMA public TO dw_lectura;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT ON TABLES TO dw_lectura;
\echo '== DESPUÉS: como dw_lectura'
SET ROLE dw_lectura;
SELECT count(*) AS hechos_visibles FROM fact_consumo_agua;
\set ON_ERROR_STOP off
DELETE FROM fact_consumo_agua WHERE false;
UPDATE dim_indice_des SET indice_des = indice_des WHERE false;
INSERT INTO dim_indice_des (indice_des) VALUES ('x');
\echo '   ^ DESPUÉS: DELETE, UPDATE e INSERT deben mostrar ERROR: permission denied'
RESET ROLE;

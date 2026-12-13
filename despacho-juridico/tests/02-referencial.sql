-- Práctica 5, ejercicios 2.2 y 2.3: acciones referenciales con datos reales.
\set ON_ERROR_STOP on
\set VERBOSITY terse
\i tests/helpers.sql

\echo '== ON DELETE CASCADE: borrar el asunto 5 borra todo lo que cuelga de él'
BEGIN;
SELECT 'antes' AS momento,
  (SELECT count(*) FROM asunto       WHERE id_asunto = 5) AS asunto,
  (SELECT count(*) FROM intervencion WHERE id_asunto = 5) AS intervencion,
  (SELECT count(*) FROM participacion WHERE id_asunto = 5) AS participacion,
  (SELECT count(*) FROM actuacion    WHERE id_asunto = 5) AS actuacion,
  (SELECT count(*) FROM termino      WHERE id_asunto = 5) AS termino,
  (SELECT count(*) FROM audiencia    WHERE id_asunto = 5) AS audiencia;
DELETE FROM asunto WHERE id_asunto = 5;
SELECT 'despues' AS momento,
  (SELECT count(*) FROM asunto       WHERE id_asunto = 5) AS asunto,
  (SELECT count(*) FROM intervencion WHERE id_asunto = 5) AS intervencion,
  (SELECT count(*) FROM participacion WHERE id_asunto = 5) AS participacion,
  (SELECT count(*) FROM actuacion    WHERE id_asunto = 5) AS actuacion,
  (SELECT count(*) FROM termino      WHERE id_asunto = 5) AS termino,
  (SELECT count(*) FROM audiencia    WHERE id_asunto = 5) AS audiencia;
ROLLBACK;

\echo '== ON DELETE RESTRICT: no se puede borrar un juzgado con asuntos'
SELECT (SELECT count(*) FROM asunto WHERE id_juzgado = 1) AS asuntos_del_juzgado_1;
CALL pg_temp.espera_error($$DELETE FROM juzgado WHERE id_juzgado = 1$$, '23503');

\echo '== ON DELETE RESTRICT: no se puede borrar un abogado que participa en asuntos'
CALL pg_temp.espera_error($$DELETE FROM abogado WHERE cedula = (SELECT cedula FROM participacion LIMIT 1)$$, '23503');

\echo '== ON DELETE RESTRICT: no se puede borrar una parte que interviene en un asunto'
CALL pg_temp.espera_error($$DELETE FROM parte WHERE id_parte = (SELECT id_parte FROM intervencion LIMIT 1)$$, '23503');

\echo '== ON DELETE NO ACTION: no se puede quitar la participación de quien tiene audiencias'
CALL pg_temp.espera_error($$DELETE FROM participacion WHERE (id_asunto, cedula, id_rol) = (SELECT id_asunto, cedula, id_rol FROM audiencia LIMIT 1)$$, '23503');

\echo '== ON UPDATE CASCADE: cambiar la clave del juzgado 2 arrastra a sus asuntos'
BEGIN;
SELECT 'antes' AS momento, (SELECT count(*) FROM asunto WHERE id_juzgado = 2) AS asuntos_en_2,
       (SELECT count(*) FROM asunto WHERE id_juzgado = 1000) AS asuntos_en_1000;
UPDATE juzgado SET id_juzgado = 1000 WHERE id_juzgado = 2;
SELECT 'despues' AS momento, (SELECT count(*) FROM asunto WHERE id_juzgado = 2) AS asuntos_en_2,
       (SELECT count(*) FROM asunto WHERE id_juzgado = 1000) AS asuntos_en_1000;
ROLLBACK;

\echo '== INSERT con clave foránea inexistente'
CALL pg_temp.espera_error($$INSERT INTO actuacion (id_asunto, no_actuacion, fecha, tipo) VALUES (999999, 1, DATE '2026-01-05', 'demanda')$$, '23503');

\echo '== Orden de carga: una hija antes que su padre se rechaza (por eso poblar.sql carga primero juzgado, abogado, rol, parte...)'
CALL pg_temp.espera_error($$INSERT INTO audiencia (id_asunto, cedula, id_rol, fecha, hora, sala) VALUES (999999, '0000000', 1, DATE '2027-01-04', '10:00', 'Sala A')$$, '23503');

\echo '== Comprobaciones que deben salir en CERO: claves foráneas huérfanas (una por restricción)'
DO $$
DECLARE r RECORD; n BIGINT; cond TEXT; total BIGINT := 0;
BEGIN
  FOR r IN SELECT c.conname, c.conrelid::regclass AS hija, c.confrelid::regclass AS padre,
                  c.conkey, c.confkey, c.conrelid, c.confrelid AS padre_oid
             FROM pg_constraint c WHERE c.contype = 'f' ORDER BY c.conname LOOP
    SELECT string_agg(format('p.%I = h.%I', pa.attname, ha.attname), ' AND ')
      INTO cond
      FROM unnest(r.conkey, r.confkey) AS k(hc, pc)
      JOIN pg_attribute ha ON ha.attrelid = r.conrelid AND ha.attnum = k.hc
      JOIN pg_attribute pa ON pa.attrelid = r.padre_oid AND pa.attnum = k.pc;
    EXECUTE format('SELECT count(*) FROM %s h WHERE NOT EXISTS (SELECT 1 FROM %s p WHERE %s)', r.hija, r.padre, cond) INTO n;
    RAISE NOTICE '% -> % huérfanos', rpad(r.conname, 34), n;
    total := total + n;
  END LOOP;
  IF total <> 0 THEN RAISE EXCEPTION 'Hay % renglones huérfanos', total; END IF;
END $$;

\echo '== Duplicados en columnas únicas (debe salir vacío)'
SELECT curp, count(*) FROM persona_fisica WHERE curp IS NOT NULL GROUP BY curp HAVING count(*) > 1;
SELECT rfc, count(*) FROM persona_moral WHERE rfc IS NOT NULL GROUP BY rfc HAVING count(*) > 1;
SELECT cedula, fecha, hora, count(*) FROM audiencia GROUP BY 1, 2, 3 HAVING count(*) > 1;
SELECT id_juzgado, num_expediente, count(*) FROM asunto GROUP BY 1, 2 HAVING count(*) > 1;

\echo '== Nulos en columnas que no los admiten (debe salir vacío)'
SELECT 'asunto sin juzgado' AS problema, count(*) FROM asunto WHERE id_juzgado IS NULL
UNION ALL SELECT 'audiencia sin abogado', count(*) FROM audiencia WHERE cedula IS NULL
UNION ALL SELECT 'actuacion sin fecha', count(*) FROM actuacion WHERE fecha IS NULL
UNION ALL SELECT 'termino sin vencimiento', count(*) FROM termino WHERE fecha_vencimiento IS NULL;

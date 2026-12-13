-- Práctica 9-12, ejercicio 4.2: pruebas de los cuatro disparadores.
\set ON_ERROR_STOP on
\set VERBOSITY terse
\i tests/helpers.sql

\echo '== Disparador 1 (BEFORE): un término no puede vencer antes que su actuación'
SELECT id_asunto, no_actuacion, fecha AS fecha_actuacion FROM actuacion WHERE id_asunto = 1 AND no_actuacion = 1 \gset act_
CALL pg_temp.espera_error(format('INSERT INTO termino (id_asunto, no_actuacion, no_termino, fecha_vencimiento) VALUES (%s, %s, 99, DATE %L - 1)', :act_id_asunto, :act_no_actuacion, :'act_fecha_actuacion'), '23514');
\echo '   Y un término que vence el mismo día o después sí se acepta:'
BEGIN;
INSERT INTO termino (id_asunto, no_actuacion, no_termino, fecha_vencimiento)
VALUES (:act_id_asunto, :act_no_actuacion, 99, :'act_fecha_actuacion'::date + 5) RETURNING id_asunto, no_termino, fecha_vencimiento;
ROLLBACK;

\echo '== Disparador 2 (BEFORE): no se programan audiencias en sábado ni domingo'
SELECT id_asunto, cedula, id_rol FROM participacion ORDER BY id_asunto LIMIT 1 \gset par_
CALL pg_temp.espera_error(format('INSERT INTO audiencia (id_asunto, cedula, id_rol, fecha, hora, sala) VALUES (%s, %L, %s, DATE ''2027-01-02'', ''10:00'', ''Sala A'')', :par_id_asunto, :'par_cedula', :par_id_rol), '23514');
\echo '   El lunes siguiente sí se acepta:'
BEGIN;
INSERT INTO audiencia (id_asunto, cedula, id_rol, fecha, hora, sala)
VALUES (:par_id_asunto, :'par_cedula', :par_id_rol, DATE '2027-01-04', '10:00', 'Sala A') RETURNING id_audiencia, fecha, to_char(fecha, 'TMDay') AS dia;
ROLLBACK;

\echo '== Disparador 3 (AFTER): cada cambio de estado queda en la bitácora'
BEGIN;
SELECT id_asunto FROM asunto WHERE estado = 'activo' ORDER BY id_asunto LIMIT 1 \gset aud_
SELECT count(*) AS renglones_en_bitacora_antes FROM bitacora_asunto WHERE id_asunto = :aud_id_asunto;
UPDATE asunto SET estado = 'suspendido' WHERE id_asunto = :aud_id_asunto;
UPDATE asunto SET estado = 'suspendido' WHERE id_asunto = :aud_id_asunto;   -- mismo valor: NO audita
UPDATE asunto SET estado = 'activo'     WHERE id_asunto = :aud_id_asunto;
SELECT id_asunto, estado_anterior, estado_nuevo, usuario FROM bitacora_asunto WHERE id_asunto = :aud_id_asunto ORDER BY id_bitacora;
ROLLBACK;

\echo '== Disparador 4 (AFTER): total_actuaciones se mantiene solo'
BEGIN;
SELECT total_actuaciones AS antes FROM asunto WHERE id_asunto = 1;
INSERT INTO actuacion (id_asunto, no_actuacion, fecha, tipo) VALUES (1, 100, DATE '2026-12-01', 'promocion');
SELECT total_actuaciones AS despues_de_insertar FROM asunto WHERE id_asunto = 1;
DELETE FROM actuacion WHERE id_asunto = 1 AND no_actuacion = 100;
SELECT total_actuaciones AS despues_de_borrar FROM asunto WHERE id_asunto = 1;
ROLLBACK;
\echo '   Consistencia global (renglones donde el derivado difiere del conteo real; debe ser 0):'
SELECT count(*) AS desajustes FROM asunto a WHERE a.total_actuaciones <> (SELECT count(*) FROM actuacion x WHERE x.id_asunto = a.id_asunto);

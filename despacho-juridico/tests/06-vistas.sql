-- Práctica 9-12, ejercicio 2.2: tres vistas, cada una con su propósito.
\set ON_ERROR_STOP on
\set VERBOSITY terse
\i tests/helpers.sql

\echo '== Vista de REPORTE: v_agenda_audiencias (próximas 5 audiencias a partir del 14-dic-2026)'
SELECT fecha, hora, juzgado, num_expediente, abogado, rol
  FROM v_agenda_audiencias WHERE fecha >= DATE '2026-12-14' ORDER BY fecha, hora LIMIT 5;
\echo '   No es actualizable (reúne cinco tablas):'
CALL pg_temp.espera_error($$UPDATE v_agenda_audiencias SET sala = 'Sala Z'$$, '55000');

\echo '== Vista de SEGURIDAD: v_asunto_resumen (lo único de los asuntos que ve despacho_consulta)'
BEGIN;
SET LOCAL ROLE despacho_consulta;
SELECT num_expediente, materia, estado, juzgado FROM v_asunto_resumen ORDER BY id_asunto LIMIT 3;
SAVEPOINT s;
CALL pg_temp.espera_error($$SELECT * FROM parte$$, '42501');
CALL pg_temp.espera_error($$SELECT monto_reclamado FROM juicio_civil$$, '42501');
ROLLBACK TO s;
ROLLBACK;

\echo '== Vista ACTUALIZABLE: v_asuntos_activos (con WITH CHECK OPTION)'
BEGIN;
SELECT id_asunto, num_expediente FROM v_asuntos_activos ORDER BY id_asunto LIMIT 1 \gset va_
\echo '   UPDATE a través de la vista (cambia el expediente del asunto base):'
UPDATE v_asuntos_activos SET num_expediente = 'EDITADO-1/2026' WHERE id_asunto = :va_id_asunto;
SELECT id_asunto, num_expediente FROM asunto WHERE id_asunto = :va_id_asunto;
\echo '   INSERT a través de la vista:'
INSERT INTO v_asuntos_activos (id_juzgado, num_expediente, materia) VALUES (1, 'VISTA-INS/2026', 'civil')
RETURNING num_expediente, estado;
\echo '   Pero WITH CHECK OPTION impide sacar un renglón de la vista:'
SAVEPOINT s;
CALL pg_temp.espera_error(format('UPDATE v_asuntos_activos SET estado = ''concluido'' WHERE id_asunto = %s', :va_id_asunto), '44000');
ROLLBACK TO s;
\echo '   Un asunto concluido no aparece en la vista, así que no se puede tocar por ella:'
UPDATE v_asuntos_activos SET num_expediente = 'X' WHERE estado = 'concluido';
ROLLBACK;

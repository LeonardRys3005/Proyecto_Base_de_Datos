-- Práctica 9-12, ejercicios 4.3 y 4.4: procedimientos con validación y transacción.
-- Se ejecuta como superusuario y cambia a despacho_app con SET ROLE: así se prueba
-- exactamente lo que el rol de la aplicación puede y no puede hacer.
\set ON_ERROR_STOP on
\set VERBOSITY terse
\i tests/helpers.sql

SELECT cedula FROM abogado ORDER BY cedula LIMIT 1 \gset ab_

\echo '== registrar_asunto: alta completa y atómica (cliente persona física)'
BEGIN;
SET LOCAL ROLE despacho_app;
CALL registrar_asunto(3, '777/2026', 'civil', 'Pago de pesos', 250000, NULL,
                      'Cliente Nuevo Prueba', 'fisica', 'NUPC900101HDFRRL09', NULL,
                      'actor', :'ab_cedula', '5512345678');
SELECT id_asunto, num_expediente, materia, estado FROM asunto WHERE num_expediente = '777/2026' \gset nuevo_
SELECT :nuevo_id_asunto AS id_asunto_nuevo;
SELECT 'juicio_civil' AS tabla, count(*) FROM juicio_civil WHERE id_asunto = :nuevo_id_asunto
UNION ALL SELECT 'intervencion (cliente)', count(*) FROM intervencion WHERE id_asunto = :nuevo_id_asunto AND es_cliente
UNION ALL SELECT 'participacion (Responsable)', count(*) FROM participacion WHERE id_asunto = :nuevo_id_asunto AND id_rol = 1;
ROLLBACK;

\echo '== registrar_asunto: falla a la mitad (CURP inválida) y NO queda nada a medias'
SELECT count(*) AS asuntos_antes FROM asunto \gset
CALL pg_temp.espera_error(format('CALL registrar_asunto(3, ''778/2026'', ''civil'', ''Pago de pesos'', 1000, NULL, ''Cliente Malo'', ''fisica'', ''CURP-INVALIDA'', NULL, ''actor'', %L, NULL)', :'ab_cedula'), '23514');
SELECT count(*) = :asuntos_antes AS la_base_quedo_como_estaba FROM asunto;

\echo '== registrar_asunto: validaciones de entrada'
CALL pg_temp.espera_error(format('CALL registrar_asunto(3, ''779/2026'', ''penal'', ''X'', NULL, NULL, ''N'', ''fisica'', ''NUPC900101HDFRRL09'', NULL, ''actor'', %L, NULL)', :'ab_cedula'), '22023');
CALL pg_temp.espera_error($$CALL registrar_asunto(3, '779/2026', 'civil', 'X', NULL, NULL, 'N', 'fisica', 'NUPC900101HDFRRL09', NULL, 'actor', '0000000', NULL)$$, '23503');

\echo '== registrar_actuacion: numera sola y crea el término'
BEGIN;
SELECT id_asunto FROM asunto WHERE estado = 'activo' ORDER BY id_asunto LIMIT 1 \gset act_
SELECT max(no_actuacion) AS ultimo_antes FROM actuacion WHERE id_asunto = :act_id_asunto;
CALL registrar_actuacion(:act_id_asunto, 'promocion', DATE '2026-12-10', 'Escrito de prueba', 5);
SELECT a.no_actuacion, a.fecha, a.tipo, t.fecha_vencimiento
  FROM actuacion a LEFT JOIN termino t USING (id_asunto, no_actuacion)
 WHERE a.id_asunto = :act_id_asunto ORDER BY a.no_actuacion DESC LIMIT 1;
ROLLBACK;

\echo '== registrar_actuacion: un asunto concluido no admite actuaciones'
SELECT id_asunto FROM asunto WHERE estado = 'concluido' ORDER BY id_asunto LIMIT 1 \gset con_
CALL pg_temp.espera_error(format('CALL registrar_actuacion(%s, ''promocion'', DATE ''2026-12-10'', NULL, NULL)', :con_id_asunto), '23514');
CALL pg_temp.espera_error($$CALL registrar_actuacion(1, 'promocion', DATE '2026-12-10', NULL, -3)$$, '22023');

\echo '== cerrar_asunto: se niega si hay términos sin cumplir'
SELECT DISTINCT a.id_asunto FROM asunto a JOIN termino t USING (id_asunto) WHERE a.estado = 'activo' AND NOT t.cumplido ORDER BY 1 LIMIT 1 \gset pen_
CALL pg_temp.espera_error(format('CALL cerrar_asunto(%s, ''concluido'')', :pen_id_asunto), '23514');
\echo '== cerrar_asunto: con todos los términos cumplidos sí cierra y queda en la bitácora'
BEGIN;
SELECT a.id_asunto FROM asunto a WHERE a.estado = 'activo'
   AND NOT EXISTS (SELECT 1 FROM termino t WHERE t.id_asunto = a.id_asunto AND NOT t.cumplido)
 ORDER BY 1 LIMIT 1 \gset ok_
CALL cerrar_asunto(:ok_id_asunto, 'concluido');
SELECT id_asunto, estado FROM asunto WHERE id_asunto = :ok_id_asunto;
SELECT id_asunto, estado_anterior, estado_nuevo, usuario FROM bitacora_asunto WHERE id_asunto = :ok_id_asunto;
ROLLBACK;

\echo '== SECURITY DEFINER: despacho_app no puede escribir directo en actuacion, pero sí por el procedimiento'
BEGIN;
SET LOCAL ROLE despacho_app;
SAVEPOINT s;
CALL pg_temp.espera_error($$DELETE FROM actuacion WHERE id_asunto = 1$$, '42501');
ROLLBACK TO s;
CALL registrar_actuacion(1, 'promocion', DATE '2026-12-10', 'Por procedimiento', NULL);
SELECT 'actuaciones del asunto 1 ahora' AS dato, count(*) FROM actuacion WHERE id_asunto = 1;
ROLLBACK;

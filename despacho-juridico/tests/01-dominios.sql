-- Práctica 4, ejercicio 1.5: diez casos que intentan violar restricciones de dominio.
-- Cada caso: operación intentada, error esperado y regla protegida.
\set ON_ERROR_STOP on
\set VERBOSITY terse
\i tests/helpers.sql

\echo '== Caso 1. NOT NULL: un abogado sin nombre'
CALL pg_temp.espera_error($$INSERT INTO abogado (cedula, nombre) VALUES ('9999991', NULL)$$, '23502');

\echo '== Caso 2. DEFAULT: un asunto sin estado ni fecha toma estado activo y la fecha de hoy'
BEGIN;
INSERT INTO asunto (id_juzgado, num_expediente, materia)
VALUES (1, 'PRUEBA-DEFAULT/2026', 'civil')
RETURNING id_asunto, estado, fecha_inicio = CURRENT_DATE AS fecha_es_hoy;
ROLLBACK;

\echo '== Caso 3. UNIQUE simple: cédula repetida'
CALL pg_temp.espera_error($$INSERT INTO abogado (cedula, nombre) SELECT cedula, 'Otro Nombre' FROM abogado LIMIT 1$$, '23505');

\echo '== Caso 4. UNIQUE compuesta: mismo expediente en el mismo juzgado'
CALL pg_temp.espera_error($$INSERT INTO asunto (id_juzgado, num_expediente, materia) SELECT id_juzgado, num_expediente, materia FROM asunto LIMIT 1$$, '23505');

\echo '== Caso 5. CHECK de rango: monto reclamado igual a cero'
CALL pg_temp.espera_error($$UPDATE juicio_civil SET monto_reclamado = 0 WHERE id_asunto = 1$$, '23514');

\echo '== Caso 6. CHECK de formato: CURP mal formada'
CALL pg_temp.espera_error($$UPDATE persona_fisica SET curp = 'ABC123' WHERE id_parte = 1$$, '23514');

\echo '== Caso 7. CHECK de lista de valores: estado inexistente'
CALL pg_temp.espera_error($$UPDATE asunto SET estado = 'perdido' WHERE id_asunto = 1$$, '23514');

\echo '== Caso 8. CHECK entre columnas: domicilio con calle pero sin colonia ni CP'
CALL pg_temp.espera_error($$INSERT INTO parte (tipo_persona, nombre_razon_social, calle_numero) VALUES ('fisica', 'Prueba Domicilio', 'Calle 1')$$, '23514');

\echo '== Caso 9. CHECK de hora: audiencia a las 23:00'
CALL pg_temp.espera_error($$UPDATE audiencia SET hora = '23:00' WHERE id_audiencia = 1$$, '23514');

\echo '== Caso 10. CHECK de formato: correo sin arroba'
CALL pg_temp.espera_error($$INSERT INTO correo_parte (id_parte, correo) VALUES (1, 'sin-arroba.mx')$$, '23514');

\echo '== Caso 11. CHECK de lista: tipo de actuación fuera del catálogo'
CALL pg_temp.espera_error($$UPDATE actuacion SET tipo = 'chisme' WHERE id_asunto = 1 AND no_actuacion = 1$$, '23514');

\echo '== Todos los casos fueron rechazados como se esperaba'

-- =====================================================================
-- poblar.sql  (Práctica 4, ejercicio 1.4)
-- Carga masiva con \copy a tablas de paso y paso a las tablas reales.
--   * Repetible:  ON CONFLICT DO NOTHING; correrlo dos veces no duplica.
--   * Ordenado:   primero las tablas de las que dependen las demás.
--   * Todo o nada: poblar.sh lo ejecuta con --single-transaction y
--                  ON_ERROR_STOP; un renglón inválido revierte todo y psql
--                  dice qué restricción violó.
--   * Con cuentas: cada tabla imprime leídas / insertadas / ya existían.
-- Se ejecuta desde db/seed/datos/ (rutas relativas) con el rol despacho_app.
-- =====================================================================

\set QUIET on
\pset tuples_only on
\pset format unaligned
\pset fieldsep ' | '
\echo '--- tabla | leidas | insertadas | ya_existian'

-- Macro de cada bloque: tabla de paso, \copy, INSERT ... ON CONFLICT y cuenta.

CREATE TEMP TABLE st_juzgado (LIKE juzgado INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_juzgado FROM 'juzgado.csv' CSV HEADER
WITH i AS (
  INSERT INTO juzgado (id_juzgado, nombre, alcaldia, domicilio)
  SELECT id_juzgado, nombre, alcaldia, domicilio FROM st_juzgado
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'juzgado' AS tabla, (SELECT count(*) FROM st_juzgado) AS leidas,
       (SELECT count(*) FROM i) AS insertadas,
       (SELECT count(*) FROM st_juzgado) - (SELECT count(*) FROM i) AS ya_existian;

CREATE TEMP TABLE st_abogado (LIKE abogado INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_abogado FROM 'abogado.csv' CSV HEADER
WITH i AS (
  INSERT INTO abogado (cedula, nombre, especialidad)
  SELECT cedula, nombre, especialidad FROM st_abogado
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'abogado', (SELECT count(*) FROM st_abogado), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_abogado) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_rol (LIKE rol INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_rol FROM 'rol.csv' CSV HEADER
WITH i AS (
  INSERT INTO rol (id_rol, nombre_rol) SELECT id_rol, nombre_rol FROM st_rol
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'rol', (SELECT count(*) FROM st_rol), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_rol) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_parte (LIKE parte INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_parte FROM 'parte.csv' CSV HEADER
WITH i AS (
  INSERT INTO parte (id_parte, tipo_persona, nombre_razon_social, calle_numero, colonia, codigo_postal)
  SELECT id_parte, tipo_persona, nombre_razon_social, calle_numero, colonia, codigo_postal FROM st_parte
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'parte', (SELECT count(*) FROM st_parte), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_parte) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_pf (LIKE persona_fisica INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_pf FROM 'persona_fisica.csv' CSV HEADER
WITH i AS (
  INSERT INTO persona_fisica (id_parte, tipo_persona, curp, fecha_nacimiento)
  SELECT id_parte, tipo_persona, curp, fecha_nacimiento FROM st_pf
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'persona_fisica', (SELECT count(*) FROM st_pf), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_pf) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_pm (LIKE persona_moral INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_pm FROM 'persona_moral.csv' CSV HEADER
WITH i AS (
  INSERT INTO persona_moral (id_parte, tipo_persona, rfc, representante_legal)
  SELECT id_parte, tipo_persona, rfc, representante_legal FROM st_pm
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'persona_moral', (SELECT count(*) FROM st_pm), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_pm) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_tel (LIKE telefono_parte INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_tel FROM 'telefono_parte.csv' CSV HEADER
WITH i AS (
  INSERT INTO telefono_parte (id_parte, telefono) SELECT id_parte, telefono FROM st_tel
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'telefono_parte', (SELECT count(*) FROM st_tel), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_tel) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_correo (LIKE correo_parte INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_correo FROM 'correo_parte.csv' CSV HEADER
WITH i AS (
  INSERT INTO correo_parte (id_parte, correo) SELECT id_parte, correo FROM st_correo
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'correo_parte', (SELECT count(*) FROM st_correo), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_correo) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_asunto (LIKE asunto INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_asunto (id_asunto, id_juzgado, num_expediente, fecha_inicio, estado, materia) FROM 'asunto.csv' CSV HEADER
WITH i AS (
  INSERT INTO asunto (id_asunto, id_juzgado, num_expediente, fecha_inicio, estado, materia)
  SELECT id_asunto, id_juzgado, num_expediente, fecha_inicio, estado, materia FROM st_asunto
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'asunto', (SELECT count(*) FROM st_asunto), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_asunto) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_jc (LIKE juicio_civil INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_jc FROM 'juicio_civil.csv' CSV HEADER
WITH i AS (
  INSERT INTO juicio_civil (id_asunto, materia, tipo_accion, monto_reclamado)
  SELECT id_asunto, materia, tipo_accion, monto_reclamado FROM st_jc
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'juicio_civil', (SELECT count(*) FROM st_jc), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_jc) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_jf (LIKE juicio_familiar INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_jf FROM 'juicio_familiar.csv' CSV HEADER
WITH i AS (
  INSERT INTO juicio_familiar (id_asunto, materia, tipo_tramite, hay_menores)
  SELECT id_asunto, materia, tipo_tramite, hay_menores FROM st_jf
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'juicio_familiar', (SELECT count(*) FROM st_jf), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_jf) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_int (LIKE intervencion INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_int FROM 'intervencion.csv' CSV HEADER
WITH i AS (
  INSERT INTO intervencion (id_asunto, id_parte, rol_procesal, es_cliente)
  SELECT id_asunto, id_parte, rol_procesal, es_cliente FROM st_int
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'intervencion', (SELECT count(*) FROM st_int), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_int) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_part (LIKE participacion INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_part FROM 'participacion.csv' CSV HEADER
WITH i AS (
  INSERT INTO participacion (id_asunto, cedula, id_rol)
  SELECT id_asunto, cedula, id_rol FROM st_part
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'participacion', (SELECT count(*) FROM st_part), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_part) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_act (LIKE actuacion INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_act FROM 'actuacion.csv' CSV HEADER
WITH i AS (
  INSERT INTO actuacion (id_asunto, no_actuacion, fecha, tipo, descripcion)
  SELECT id_asunto, no_actuacion, fecha, tipo, descripcion FROM st_act
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'actuacion', (SELECT count(*) FROM st_act), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_act) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_ter (LIKE termino INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_ter FROM 'termino.csv' CSV HEADER
WITH i AS (
  INSERT INTO termino (id_asunto, no_actuacion, no_termino, fecha_vencimiento, cumplido)
  SELECT id_asunto, no_actuacion, no_termino, fecha_vencimiento, cumplido FROM st_ter
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'termino', (SELECT count(*) FROM st_ter), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_ter) - (SELECT count(*) FROM i);

CREATE TEMP TABLE st_aud (LIKE audiencia INCLUDING DEFAULTS) ON COMMIT DROP;
\copy st_aud FROM 'audiencia.csv' CSV HEADER
WITH i AS (
  INSERT INTO audiencia (id_audiencia, id_asunto, cedula, id_rol, fecha, hora, sala, resultado)
  SELECT id_audiencia, id_asunto, cedula, id_rol, fecha, hora, sala, resultado FROM st_aud
  ON CONFLICT DO NOTHING RETURNING 1)
SELECT 'audiencia', (SELECT count(*) FROM st_aud), (SELECT count(*) FROM i),
       (SELECT count(*) FROM st_aud) - (SELECT count(*) FROM i);

-- Las claves se insertaron explícitas: se reajustan las secuencias para que
-- el siguiente INSERT sin clave no choque con lo cargado.
SELECT setval(pg_get_serial_sequence('juzgado',  'id_juzgado'),  (SELECT max(id_juzgado)  FROM juzgado)),
       setval(pg_get_serial_sequence('rol',      'id_rol'),      (SELECT max(id_rol)      FROM rol)),
       setval(pg_get_serial_sequence('parte',    'id_parte'),    (SELECT max(id_parte)    FROM parte)),
       setval(pg_get_serial_sequence('asunto',   'id_asunto'),   (SELECT max(id_asunto)   FROM asunto)),
       setval(pg_get_serial_sequence('audiencia','id_audiencia'),(SELECT max(id_audiencia)FROM audiencia))
  \gset secuencia_
\echo '--- carga terminada'

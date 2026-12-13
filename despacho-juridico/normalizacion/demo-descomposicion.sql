-- Práctica 6-8, ejercicio 1.3: normalización de una tabla desnormalizada a propósito,
-- sobre la base ya poblada y SIN volver a cargar a mano: los renglones de las tablas nuevas
-- salen de la tabla plana con INSERT ... SELECT DISTINCT.
-- Se ejecuta después de la carga. Todo vive en el esquema norm (no toca las tablas reales).
\set ON_ERROR_STOP on
DROP SCHEMA IF EXISTS norm CASCADE;
CREATE SCHEMA norm;

\echo '== 1. La tabla plana (una fila por audiencia, con todo repetido)'
CREATE TABLE norm.audiencia_plana AS
SELECT au.id_audiencia, au.id_asunto, a.num_expediente, a.id_juzgado, j.nombre AS nombre_juzgado, j.alcaldia,
       au.cedula, ab.nombre AS nombre_abogado, ab.especialidad, au.id_rol, r.nombre_rol,
       au.fecha, au.hora, au.sala
  FROM public.audiencia au
  JOIN public.asunto a ON a.id_asunto = au.id_asunto
  JOIN public.juzgado j ON j.id_juzgado = a.id_juzgado
  JOIN public.abogado ab ON ab.cedula = au.cedula
  JOIN public.rol r ON r.id_rol = au.id_rol;
ALTER TABLE norm.audiencia_plana ADD PRIMARY KEY (id_audiencia);
SELECT count(*) AS renglones_en_la_plana FROM norm.audiencia_plana;

\echo '== 2. Anomalía de actualización en la plana: cambiar la alcaldía de UN juzgado obliga a tocar muchos renglones'
SELECT nombre_juzgado, count(*) AS renglones_que_repiten_la_alcaldia
  FROM norm.audiencia_plana GROUP BY nombre_juzgado ORDER BY 2 DESC LIMIT 3;

\echo '== 3. Descomposición (algoritmo de síntesis a 3FN): una tabla por dependencia con su determinante como clave'
CREATE TABLE norm.n_juzgado  AS SELECT DISTINCT id_juzgado, nombre_juzgado, alcaldia FROM norm.audiencia_plana;
CREATE TABLE norm.n_asunto   AS SELECT DISTINCT id_asunto, num_expediente, id_juzgado FROM norm.audiencia_plana;
CREATE TABLE norm.n_abogado  AS SELECT DISTINCT cedula, nombre_abogado, especialidad FROM norm.audiencia_plana;
CREATE TABLE norm.n_rol      AS SELECT DISTINCT id_rol, nombre_rol FROM norm.audiencia_plana;
CREATE TABLE norm.n_audiencia AS SELECT id_audiencia, id_asunto, cedula, id_rol, fecha, hora, sala FROM norm.audiencia_plana;
ALTER TABLE norm.n_juzgado   ADD PRIMARY KEY (id_juzgado);
ALTER TABLE norm.n_asunto    ADD PRIMARY KEY (id_asunto);
ALTER TABLE norm.n_abogado   ADD PRIMARY KEY (cedula);
ALTER TABLE norm.n_rol       ADD PRIMARY KEY (id_rol);
ALTER TABLE norm.n_audiencia ADD PRIMARY KEY (id_audiencia);
-- Si las dependencias funcionales no se cumplieran en los datos, las claves primarias de arriba
-- habrían fallado (un id con dos alcaldías distintas, por ejemplo). Ninguna falló.
ALTER TABLE norm.n_asunto    ADD FOREIGN KEY (id_juzgado) REFERENCES norm.n_juzgado;
ALTER TABLE norm.n_audiencia ADD FOREIGN KEY (id_asunto) REFERENCES norm.n_asunto;
ALTER TABLE norm.n_audiencia ADD FOREIGN KEY (cedula) REFERENCES norm.n_abogado;
ALTER TABLE norm.n_audiencia ADD FOREIGN KEY (id_rol) REFERENCES norm.n_rol;
SELECT 'n_audiencia' AS tabla, count(*) AS renglones FROM norm.n_audiencia
UNION ALL SELECT 'n_asunto', count(*) FROM norm.n_asunto
UNION ALL SELECT 'n_juzgado', count(*) FROM norm.n_juzgado
UNION ALL SELECT 'n_abogado', count(*) FROM norm.n_abogado
UNION ALL SELECT 'n_rol', count(*) FROM norm.n_rol;

\echo '== 4. Reunión sin pérdida: reconstruir la plana con las cinco tablas y compararla (ambas diferencias deben ser 0)'
CREATE VIEW norm.reconstruida AS
SELECT au.id_audiencia, au.id_asunto, a.num_expediente, a.id_juzgado, j.nombre_juzgado, j.alcaldia,
       au.cedula, ab.nombre_abogado, ab.especialidad, au.id_rol, r.nombre_rol, au.fecha, au.hora, au.sala
  FROM norm.n_audiencia au
  JOIN norm.n_asunto a ON a.id_asunto = au.id_asunto
  JOIN norm.n_juzgado j ON j.id_juzgado = a.id_juzgado
  JOIN norm.n_abogado ab ON ab.cedula = au.cedula
  JOIN norm.n_rol r ON r.id_rol = au.id_rol;
SELECT (SELECT count(*) FROM (SELECT * FROM norm.audiencia_plana EXCEPT SELECT * FROM norm.reconstruida) x) AS en_plana_y_no_en_reconstruida,
       (SELECT count(*) FROM (SELECT * FROM norm.reconstruida EXCEPT SELECT * FROM norm.audiencia_plana) x) AS en_reconstruida_y_no_en_plana,
       (SELECT count(*) FROM norm.reconstruida) = (SELECT count(*) FROM norm.audiencia_plana) AS mismo_numero_de_renglones;

\echo '== 5. Anomalía resuelta: ahora cambiar la alcaldía de un juzgado toca UN renglón'
SELECT count(*) AS renglones_con_nombre_de_juzgado_repetido_en_n_juzgado
  FROM (SELECT nombre_juzgado FROM norm.n_juzgado GROUP BY 1 HAVING count(*) > 1) x;

\echo '== 6. La descomposición coincide con las tablas reales del esquema (sin diferencias)'
SELECT (SELECT count(*) FROM (SELECT id_juzgado, nombre_juzgado, alcaldia FROM norm.n_juzgado
                              EXCEPT SELECT id_juzgado, nombre, alcaldia FROM public.juzgado WHERE id_juzgado IN (SELECT id_juzgado FROM norm.n_juzgado)) x) AS juzgados_distintos,
       (SELECT count(*) FROM (SELECT cedula, nombre_abogado FROM norm.n_abogado
                              EXCEPT SELECT cedula, nombre FROM public.abogado) x) AS abogados_distintos;

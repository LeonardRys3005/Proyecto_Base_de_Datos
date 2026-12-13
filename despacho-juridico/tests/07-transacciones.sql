-- Práctica 5, ejercicio 2.4 y Práctica 9-12, ejercicio 2.4: edición de valores y transacciones.
-- DESTRUCTIVO (hace COMMIT): correr sobre una copia de la base (ver tests/correr-todo.sh).
\set VERBOSITY terse

\echo '== 2.4.1 INSERT ... SELECT: crear los términos de seguimiento de actuaciones tipo sentencia que aún no tienen término'
SELECT count(*) AS terminos_antes FROM termino;
INSERT INTO termino (id_asunto, no_actuacion, no_termino, fecha_vencimiento)
SELECT a.id_asunto, a.no_actuacion, 1, a.fecha + 15
  FROM actuacion a
 WHERE a.tipo = 'sentencia'
   AND NOT EXISTS (SELECT 1 FROM termino t WHERE t.id_asunto = a.id_asunto AND t.no_actuacion = a.no_actuacion);
SELECT count(*) AS terminos_despues FROM termino;

\echo '== 2.4.1 Inserción que resuelve "el renglón ya existe": ON CONFLICT DO UPDATE (upsert de un abogado)'
INSERT INTO abogado (cedula, nombre, especialidad) VALUES ('1234567', 'Abogado Upsert', 'Derecho civil')
ON CONFLICT (cedula) DO UPDATE SET especialidad = EXCLUDED.especialidad;
INSERT INTO abogado (cedula, nombre, especialidad) VALUES ('1234567', 'Nombre que se ignora', 'Derecho mercantil')
ON CONFLICT (cedula) DO UPDATE SET especialidad = EXCLUDED.especialidad;
SELECT cedula, nombre, especialidad FROM abogado WHERE cedula = '1234567';

\echo '== 2.4.2 UPDATE que depende de otra tabla: los asuntos activos iniciados antes de marzo de 2023 y sin actuaciones desde 2025 pasan a suspendido'
SELECT estado, count(*) FROM asunto WHERE estado IN ('activo', 'suspendido') GROUP BY estado ORDER BY estado;
UPDATE asunto a SET estado = 'suspendido'
 WHERE a.estado = 'activo' AND a.fecha_inicio < DATE '2023-03-01'
   AND NOT EXISTS (SELECT 1 FROM actuacion x WHERE x.id_asunto = a.id_asunto AND x.fecha > DATE '2025-01-01');
SELECT estado, count(*) FROM asunto WHERE estado IN ('activo', 'suspendido') GROUP BY estado ORDER BY estado;

\echo '== 2.4.2 UPDATE con CASE: clasificar la prioridad de los términos pendientes en una columna temporal'
ALTER TABLE termino ADD COLUMN prioridad VARCHAR(10);
UPDATE termino SET prioridad = CASE
    WHEN cumplido THEN 'cerrado'
    WHEN fecha_vencimiento < DATE '2026-12-11' THEN 'vencido'
    WHEN fecha_vencimiento <= DATE '2026-12-18' THEN 'urgente'
    ELSE 'normal' END;
SELECT prioridad, count(*) FROM termino GROUP BY prioridad ORDER BY 2 DESC;
ALTER TABLE termino DROP COLUMN prioridad;

\echo '== 2.4.3 DELETE con subconsulta: borrar términos cumplidos de asuntos archivados'
SELECT count(*) AS antes FROM termino;
DELETE FROM termino t WHERE t.cumplido
   AND t.id_asunto IN (SELECT id_asunto FROM asunto WHERE estado = 'archivado');
SELECT count(*) AS despues FROM termino;

\echo '== 2.4.3 Borrado lógico vs. borrado real: un asunto "eliminado" se archiva y conserva su historia'
SELECT id_asunto FROM asunto WHERE estado = 'concluido' ORDER BY id_asunto LIMIT 1 \gset bl_
UPDATE asunto SET estado = 'archivado' WHERE id_asunto = :bl_id_asunto;
SELECT id_asunto, estado, (SELECT count(*) FROM actuacion WHERE id_asunto = :bl_id_asunto) AS actuaciones_que_se_conservan
  FROM asunto WHERE id_asunto = :bl_id_asunto;
\echo '   (Un DELETE real habría arrastrado en cascada sus actuaciones, términos, audiencias, participaciones e intervenciones.)'

\echo '== 2.4.4 Transacción de varias tablas con SAVEPOINT, reversión parcial y confirmación'
BEGIN;
SELECT id_asunto FROM asunto WHERE estado = 'activo' ORDER BY id_asunto LIMIT 1 \gset tx_
SELECT cedula FROM participacion WHERE id_asunto = :tx_id_asunto AND id_rol = 1 \gset resp_
SELECT cedula FROM abogado WHERE cedula <> :'resp_cedula' ORDER BY cedula LIMIT 1 \gset nuevo_
-- Paso 1: se suspende el asunto (tabla asunto; el disparador escribe en la bitácora)
UPDATE asunto SET estado = 'suspendido' WHERE id_asunto = :tx_id_asunto;
SAVEPOINT despues_de_suspender;
-- Paso 2 (se arrepiente): se agrega una actuación y luego se descarta
INSERT INTO actuacion (id_asunto, no_actuacion, fecha, tipo, descripcion)
VALUES (:tx_id_asunto, 500, DATE '2026-12-11', 'promocion', 'Se revierte');
ROLLBACK TO SAVEPOINT despues_de_suspender;
SELECT count(*) AS actuacion_500_existe FROM actuacion WHERE id_asunto = :tx_id_asunto AND no_actuacion = 500;
-- Paso 3: se agrega un abogado de apoyo (tabla participacion)
INSERT INTO participacion (id_asunto, cedula, id_rol) VALUES (:tx_id_asunto, :'nuevo_cedula', 2);
COMMIT;
SELECT a.id_asunto, a.estado,
       (SELECT count(*) FROM participacion p WHERE p.id_asunto = a.id_asunto AND p.cedula = :'nuevo_cedula') AS apoyo_agregado,
       (SELECT count(*) FROM bitacora_asunto b WHERE b.id_asunto = a.id_asunto) AS renglones_bitacora
  FROM asunto a WHERE a.id_asunto = :tx_id_asunto;

\echo '== 2.4.5 Transacción que falla a la mitad: se queda como estaba'
SELECT estado AS estado_antes FROM asunto WHERE id_asunto = 2 \gset
SELECT count(*) AS total_audiencias_antes FROM audiencia \gset
\set ON_ERROR_STOP off
BEGIN;
UPDATE asunto SET estado = 'archivado' WHERE id_asunto = 2;
INSERT INTO audiencia (id_asunto, cedula, id_rol, fecha, hora, sala)
SELECT id_asunto, cedula, id_rol, DATE '2027-01-02', '10:00', 'Sala A' FROM participacion WHERE id_asunto = 2 LIMIT 1;
-- ^ sábado: el disparador la rechaza y la transacción queda abortada
COMMIT;   -- PostgreSQL convierte el COMMIT en ROLLBACK porque la transacción falló
\set ON_ERROR_STOP on
SELECT (SELECT estado FROM asunto WHERE id_asunto = 2) = :'estado_antes' AS el_asunto_conserva_su_estado,
       (SELECT count(*) FROM audiencia) = :total_audiencias_antes AS audiencias_intactas;

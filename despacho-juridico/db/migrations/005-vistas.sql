-- =====================================================================
-- 005-vistas.sql  (Práctica 9-12, ejercicio 2.2)
-- Tres vistas con tres propósitos distintos.
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. Vista de REPORTE: la agenda de audiencias, con los nombres en lugar
--    de las claves. Une cinco tablas; no es actualizable.
-- ---------------------------------------------------------------------
CREATE VIEW v_agenda_audiencias AS
SELECT au.fecha,
       au.hora,
       au.sala,
       j.nombre         AS juzgado,
       a.num_expediente,
       a.materia,
       ab.nombre        AS abogado,
       r.nombre_rol     AS rol,
       au.resultado
  FROM audiencia au
  JOIN asunto  a  ON a.id_asunto = au.id_asunto
  JOIN juzgado j  ON j.id_juzgado = a.id_juzgado
  JOIN abogado ab ON ab.cedula = au.cedula
  JOIN rol     r  ON r.id_rol = au.id_rol;

-- ---------------------------------------------------------------------
-- 2. Vista de SEGURIDAD: resumen de asuntos sin datos personales de las
--    partes ni montos. Es lo único de los asuntos que ve el rol de
--    consulta (ver 006-roles-y-permisos.sql).
-- ---------------------------------------------------------------------
CREATE VIEW v_asunto_resumen AS
SELECT a.id_asunto,
       a.num_expediente,
       a.materia,
       a.estado,
       a.fecha_inicio,
       a.total_actuaciones,
       j.nombre   AS juzgado,
       j.alcaldia
  FROM asunto a
  JOIN juzgado j ON j.id_juzgado = a.id_juzgado;

-- ---------------------------------------------------------------------
-- 3. Vista ACTUALIZABLE: los asuntos activos. Es una vista simple (una
--    sola tabla, sin agregados), así que PostgreSQL acepta INSERT, UPDATE
--    y DELETE sobre ella. WITH CHECK OPTION impide que una modificación
--    deje un renglón fuera de la vista (por ejemplo, pasarlo a 'concluido').
-- ---------------------------------------------------------------------
CREATE VIEW v_asuntos_activos AS
SELECT id_asunto, id_juzgado, num_expediente, fecha_inicio, estado, materia
  FROM asunto
 WHERE estado = 'activo'
WITH CHECK OPTION;

-- Vista extra de reporte para la aplicación: términos por vencer.
CREATE VIEW v_terminos_pendientes AS
SELECT a.num_expediente,
       j.nombre            AS juzgado,
       t.no_actuacion,
       t.no_termino,
       t.fecha_vencimiento,
       t.fecha_vencimiento - DATE '2026-12-11' AS dias_restantes,
       CASE
           WHEN t.fecha_vencimiento < DATE '2026-12-11'  THEN 'vencido'
           WHEN t.fecha_vencimiento <= DATE '2026-12-18' THEN 'urgente'
           ELSE 'en tiempo'
       END                 AS situacion
  FROM termino t
  JOIN asunto  a ON a.id_asunto = t.id_asunto
  JOIN juzgado j ON j.id_juzgado = a.id_juzgado
 WHERE NOT t.cumplido;

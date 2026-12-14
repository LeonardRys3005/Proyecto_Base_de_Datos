-- Verificación de un registro hecho desde la aplicación pública.
-- Sustituye '426/2026' por el número de expediente que registraste.
SELECT a.id_asunto, a.num_expediente, a.materia, a.estado, a.fecha_inicio,
       j.nombre AS juzgado
  FROM asunto a JOIN juzgado j USING (id_juzgado)
 WHERE a.num_expediente = '426/2026';

-- Sus partes y abogados (misma clave id_asunto):
SELECT i.id_asunto, p.nombre_razon_social, i.rol_procesal
  FROM intervencion i JOIN parte p USING (id_parte)
 WHERE i.id_asunto = (SELECT id_asunto FROM asunto WHERE num_expediente = '426/2026');

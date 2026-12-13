-- Tema: INTERSECT
-- Pregunta: ¿Qué abogados han sido Responsables tanto en asuntos civiles como en familiares?
-- Correcta porque: Cada rama arroja las cédulas de los Responsables de una materia; INTERSECT deja solo las que aparecen en ambas.

SELECT ab.cedula, ab.nombre
  FROM abogado ab
 WHERE ab.cedula IN (
        SELECT p.cedula FROM participacion p JOIN asunto a ON a.id_asunto = p.id_asunto
         WHERE p.id_rol = 1 AND a.materia = 'civil'
        INTERSECT
        SELECT p.cedula FROM participacion p JOIN asunto a ON a.id_asunto = p.id_asunto
         WHERE p.id_rol = 1 AND a.materia = 'familiar')
 ORDER BY ab.nombre;

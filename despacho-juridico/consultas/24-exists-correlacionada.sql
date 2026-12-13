-- Tema: Subconsulta correlacionada con EXISTS
-- Pregunta: ¿Qué abogados han tenido al menos una audiencia en la que se citó para sentencia?
-- Correcta porque: EXISTS se evalúa por cada abogado de la consulta externa y basta con que exista una audiencia; no multiplica renglones como lo haría un JOIN.

SELECT ab.cedula, ab.nombre
  FROM abogado ab
 WHERE EXISTS (SELECT 1
                 FROM audiencia au
                WHERE au.cedula = ab.cedula
                  AND au.resultado = 'Se cita para sentencia')
 ORDER BY ab.nombre;

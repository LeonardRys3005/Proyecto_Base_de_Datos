-- Tema: Subconsulta con IN
-- Pregunta: ¿Cómo se llaman los clientes de asuntos familiares en los que hay menores?
-- Correcta porque: La subconsulta produce los id_parte que son cliente en un asunto con menores; la consulta externa solo traduce esas claves a nombres.

SELECT DISTINCT p.id_parte, p.nombre_razon_social
  FROM parte p
 WHERE p.id_parte IN (
        SELECT i.id_parte
          FROM intervencion i
          JOIN juicio_familiar jf ON jf.id_asunto = i.id_asunto
         WHERE i.es_cliente AND jf.hay_menores)
 ORDER BY p.nombre_razon_social;

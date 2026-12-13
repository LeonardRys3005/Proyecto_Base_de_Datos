-- Tema: Subconsulta en FROM (tabla derivada)
-- Pregunta: ¿Cuántas actuaciones tiene en promedio un asunto civil y uno familiar?
-- Correcta porque: Primero se cuenta por asunto (tabla derivada t) y luego se promedia por materia; promediar directamente sobre actuacion daría otra cosa (promedio por actuación, no por asunto).

SELECT t.materia, COUNT(*) AS asuntos, ROUND(AVG(t.n), 2) AS actuaciones_por_asunto
  FROM (SELECT a.id_asunto, a.materia, COUNT(x.no_actuacion) AS n
          FROM asunto a
          LEFT JOIN actuacion x ON x.id_asunto = a.id_asunto
         GROUP BY a.id_asunto, a.materia) t
 GROUP BY t.materia
 ORDER BY t.materia;

-- Tema: Subconsulta escalar correlacionada
-- Pregunta: ¿Cuándo fue la última actuación de cada uno de los 10 asuntos con actuación más reciente?
-- Correcta porque: La subconsulta del SELECT se ejecuta por cada asunto con su id_asunto; MAX(fecha) es la última actuación de ese asunto.

SELECT a.num_expediente,
       (SELECT MAX(x.fecha) FROM actuacion x WHERE x.id_asunto = a.id_asunto) AS ultima_actuacion
  FROM asunto a
 ORDER BY ultima_actuacion DESC, a.num_expediente
 LIMIT 10;

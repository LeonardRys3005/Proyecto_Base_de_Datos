-- Tema: WITH y dos funciones de ventana
-- Pregunta: ¿Cuáles son los dos asuntos con más actuaciones de cada juzgado civil, con su posición por ROW_NUMBER y por RANK?
-- Correcta porque: La CTE numera dentro de cada juzgado (PARTITION BY); ROW_NUMBER rompe empates con id_asunto y RANK los deja con la misma posición, por eso pueden diferir.

WITH ordenados AS (
  SELECT j.nombre AS juzgado, a.num_expediente, a.total_actuaciones,
         ROW_NUMBER() OVER (PARTITION BY j.id_juzgado ORDER BY a.total_actuaciones DESC, a.id_asunto) AS fila,
         RANK()       OVER (PARTITION BY j.id_juzgado ORDER BY a.total_actuaciones DESC) AS posicion
    FROM asunto a
    JOIN juzgado j ON j.id_juzgado = a.id_juzgado
   WHERE a.materia = 'civil')
SELECT *
  FROM ordenados
 WHERE fila <= 2
 ORDER BY juzgado, fila;

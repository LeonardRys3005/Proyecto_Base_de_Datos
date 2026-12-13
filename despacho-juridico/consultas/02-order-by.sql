-- Tema: ORDER BY de varias columnas
-- Pregunta: ¿Cuáles son los 10 asuntos activos iniciados más recientemente (desempate por expediente)?
-- Correcta porque: Se ordena por fecha descendente y luego por expediente; LIMIT 10 recorta después de ordenar.

SELECT num_expediente, id_juzgado, fecha_inicio
  FROM asunto
 WHERE estado = 'activo'
 ORDER BY fecha_inicio DESC, num_expediente
 LIMIT 10;

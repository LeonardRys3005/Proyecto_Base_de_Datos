-- Tema: Reunión de más de tres tablas
-- Pregunta: ¿Cuál es la agenda de audiencias del 14 al 18 de diciembre de 2026, con juzgado, abogado y rol?
-- Correcta porque: Cinco tablas encadenadas por sus claves; cada audiencia tiene exactamente un asunto, un abogado y un rol, por lo que no hay duplicados.

SELECT au.fecha, au.hora, au.sala, j.nombre AS juzgado, a.num_expediente,
       ab.nombre AS abogado, r.nombre_rol AS rol
  FROM audiencia au
  JOIN asunto  a  ON a.id_asunto = au.id_asunto
  JOIN juzgado j  ON j.id_juzgado = a.id_juzgado
  JOIN abogado ab ON ab.cedula = au.cedula
  JOIN rol     r  ON r.id_rol = au.id_rol
 WHERE au.fecha BETWEEN DATE '2026-12-14' AND DATE '2026-12-18'
 ORDER BY au.fecha, au.hora;

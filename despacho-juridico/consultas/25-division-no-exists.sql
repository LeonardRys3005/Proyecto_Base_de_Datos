-- Tema: División relacional (pregunta con «todos»)
-- Pregunta: ¿Qué abogados participan en todos los asuntos del Juzgado 12.º Civil?
-- Correcta porque: «Todos» se expresa como «no existe un asunto del juzgado en el que el abogado no participe». El generador hizo que un abogado participe en los 5 asuntos de ese juzgado y otro en 4 de 5; solo el primero debe aparecer.

SELECT ab.cedula, ab.nombre
  FROM abogado ab
 WHERE NOT EXISTS (
        SELECT 1
          FROM asunto a
         WHERE a.id_juzgado = (SELECT id_juzgado FROM juzgado WHERE nombre = 'Juzgado 12.º Civil')
           AND NOT EXISTS (SELECT 1 FROM participacion p
                            WHERE p.id_asunto = a.id_asunto AND p.cedula = ab.cedula))
 ORDER BY ab.nombre;

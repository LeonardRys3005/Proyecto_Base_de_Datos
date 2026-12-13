-- Tema: CASE para clasificar
-- Pregunta: ¿Cuántos términos sin cumplir están vencidos, son urgentes (vencen en 7 días) o están en tiempo, al 11 de diciembre de 2026?
-- Correcta porque: CASE asigna una sola categoría a cada término (los WHEN se evalúan en orden); la suma de las cuentas iguala los términos no cumplidos.

SELECT CASE
         WHEN fecha_vencimiento <  DATE '2026-12-11' THEN 'vencido'
         WHEN fecha_vencimiento <= DATE '2026-12-18' THEN 'urgente'
         ELSE 'en tiempo'
       END AS situacion,
       COUNT(*) AS terminos
  FROM termino
 WHERE NOT cumplido
 GROUP BY 1
 ORDER BY 2 DESC;

-- Tema: Ventana con acumulado
-- Pregunta: ¿Cuántos asuntos nuevos hubo cada mes de 2026 y cuántos van acumulados en el año?
-- Correcta porque: SUM(n) OVER (ORDER BY mes) suma de enero hasta el mes actual; el último acumulado debe igualar el total de asuntos iniciados en 2026.

WITH por_mes AS (
  SELECT date_trunc('month', fecha_inicio)::date AS mes, COUNT(*) AS nuevos
    FROM asunto
   WHERE fecha_inicio >= DATE '2026-01-01'
   GROUP BY 1)
SELECT mes, nuevos, SUM(nuevos) OVER (ORDER BY mes) AS acumulado
  FROM por_mes
 ORDER BY mes;

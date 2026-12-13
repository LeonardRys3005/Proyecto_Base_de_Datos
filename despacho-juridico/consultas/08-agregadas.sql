-- Tema: Funciones agregadas
-- Pregunta: ¿Cuántos juicios civiles hay y cuáles son el monto mínimo, máximo, promedio y total reclamado?
-- Correcta porque: COUNT(*) cuenta los 150 juicios; COUNT(monto_reclamado) y las demás agregadas ignoran los NULL, por eso las dos cuentas difieren.

SELECT COUNT(*)               AS juicios,
       COUNT(monto_reclamado) AS con_monto,
       MIN(monto_reclamado)   AS minimo,
       MAX(monto_reclamado)   AS maximo,
       ROUND(AVG(monto_reclamado), 2) AS promedio,
       SUM(monto_reclamado)   AS total
  FROM juicio_civil;

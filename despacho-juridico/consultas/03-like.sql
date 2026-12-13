-- Tema: Patrones con LIKE
-- Pregunta: ¿Qué partes físicas llevan el apellido García?
-- Correcta porque: El patrón '%García%' reconoce el apellido en cualquier posición; se restringe a personas físicas para no traer razones sociales.

SELECT id_parte, nombre_razon_social
  FROM parte
 WHERE tipo_persona = 'fisica'
   AND nombre_razon_social LIKE '%García%'
 ORDER BY nombre_razon_social;

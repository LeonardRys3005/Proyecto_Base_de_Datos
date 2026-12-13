-- Tema: Valores nulos
-- Pregunta: ¿Qué partes no tienen domicilio registrado?
-- Correcta porque: Con NULL no sirve '= NULL' (daría desconocido); se usa IS NULL. El generador dejó 10 % de las partes sin domicilio.

SELECT id_parte, tipo_persona, nombre_razon_social
  FROM parte
 WHERE calle_numero IS NULL
 ORDER BY id_parte;

-- =====================================================================
-- 002-dominios.sql  (Práctica 4, ejercicio 1.2)
-- Restricciones de dominio que faltaban en el esquema de la Práctica 3.
-- Cada una con la regla del negocio que protege.
-- =====================================================================

-- R: los juzgados del despacho litigan solo en la Ciudad de México.
ALTER TABLE juzgado ADD CONSTRAINT ck_juzgado_alcaldia CHECK (alcaldia IN (
    'Álvaro Obregón', 'Azcapotzalco', 'Benito Juárez', 'Coyoacán',
    'Cuajimalpa de Morelos', 'Cuauhtémoc', 'Gustavo A. Madero', 'Iztacalco',
    'Iztapalapa', 'La Magdalena Contreras', 'Miguel Hidalgo', 'Milpa Alta',
    'Tláhuac', 'Tlalpan', 'Venustiano Carranza', 'Xochimilco'));

-- R: un abogado y una parte tienen nombre real, no una cadena de espacios.
ALTER TABLE abogado ADD CONSTRAINT ck_abogado_nombre
    CHECK (length(btrim(nombre)) >= 3);
ALTER TABLE parte ADD CONSTRAINT ck_parte_nombre
    CHECK (length(btrim(nombre_razon_social)) >= 2);

-- R: una persona física no nació antes de 1900.
ALTER TABLE persona_fisica ADD CONSTRAINT ck_persona_fisica_nacimiento
    CHECK (fecha_nacimiento IS NULL OR fecha_nacimiento >= DATE '1900-01-01');

-- R: el despacho no maneja expedientes anteriores al año 2000.
ALTER TABLE asunto ADD CONSTRAINT ck_asunto_fecha_inicio
    CHECK (fecha_inicio >= DATE '2000-01-01');

-- R: los juzgados atienden audiencias de 8:00 a 18:00.
ALTER TABLE audiencia ADD CONSTRAINT ck_audiencia_hora
    CHECK (hora BETWEEN TIME '08:00' AND TIME '18:00');

-- R: las actuaciones de un expediente pertenecen a un catálogo cerrado.
ALTER TABLE actuacion ADD CONSTRAINT ck_actuacion_tipo CHECK (tipo IN (
    'demanda', 'contestacion', 'acuerdo', 'promocion',
    'notificacion', 'audiencia', 'sentencia', 'recurso'));

-- R: fechas de actuaciones y términos dentro de un rango razonable.
ALTER TABLE actuacion ADD CONSTRAINT ck_actuacion_fecha
    CHECK (fecha >= DATE '2000-01-01');
ALTER TABLE termino ADD CONSTRAINT ck_termino_fecha
    CHECK (fecha_vencimiento >= DATE '2000-01-01');

-- R: el domicilio se captura completo o no se captura (calle, colonia y CP
-- van juntos). Es una restricción ENTRE COLUMNAS.
ALTER TABLE parte ADD CONSTRAINT ck_parte_domicilio_completo CHECK (
    (calle_numero IS NULL) = (colonia IS NULL)
    AND (colonia IS NULL) = (codigo_postal IS NULL));

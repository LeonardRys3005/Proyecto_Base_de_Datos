-- =====================================================================
-- 003-reglas-disparadores.sql  (Práctica 9-12, ejercicio 4.2)
-- Cuatro disparadores sobre el despacho:
--   1. BEFORE: rechaza un término que vence antes que su actuación.
--   2. BEFORE: rechaza audiencias en sábado o domingo.
--   3. AFTER : audita todo cambio de estado de un asunto (bitácora).
--   4. AFTER : mantiene el dato derivado asunto.total_actuaciones.
-- Las funciones que escriben en tablas que el rol de la aplicación no
-- puede modificar directamente son SECURITY DEFINER.
-- =====================================================================

-- Dato derivado (redundancia deliberada, ver normalizacion/).
ALTER TABLE asunto ADD COLUMN total_actuaciones INTEGER NOT NULL DEFAULT 0;
ALTER TABLE asunto ADD CONSTRAINT ck_asunto_total_actuaciones
    CHECK (total_actuaciones >= 0);

-- La bitácora no tiene clave foránea al asunto: debe sobrevivirle.
CREATE TABLE bitacora_asunto (
    id_bitacora      BIGINT GENERATED ALWAYS AS IDENTITY,
    id_asunto        INTEGER     NOT NULL,
    estado_anterior  VARCHAR(12) NOT NULL,
    estado_nuevo     VARCHAR(12) NOT NULL,
    usuario          NAME        NOT NULL DEFAULT session_user,
    momento          TIMESTAMPTZ NOT NULL DEFAULT now(),
    CONSTRAINT pk_bitacora_asunto PRIMARY KEY (id_bitacora),
    CONSTRAINT ck_bitacora_cambio CHECK (estado_anterior <> estado_nuevo)
);

-- ---------------------------------------------------------------------
-- 1. Término que vence antes de la actuación que lo origina
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_termino_fecha() RETURNS trigger
LANGUAGE plpgsql AS $$
DECLARE
    v_fecha DATE;
BEGIN
    SELECT fecha INTO v_fecha
      FROM actuacion
     WHERE id_asunto = NEW.id_asunto AND no_actuacion = NEW.no_actuacion;
    IF NEW.fecha_vencimiento < v_fecha THEN
        RAISE EXCEPTION
            'El término vence el % y la actuación que lo origina es del %',
            NEW.fecha_vencimiento, v_fecha
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END $$;

CREATE TRIGGER trg_termino_fecha
    BEFORE INSERT OR UPDATE OF fecha_vencimiento ON termino
    FOR EACH ROW EXECUTE FUNCTION fn_termino_fecha();

-- ---------------------------------------------------------------------
-- 2. Audiencias solo en día hábil (lunes a viernes)
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_audiencia_habil() RETURNS trigger
LANGUAGE plpgsql AS $$
BEGIN
    IF EXTRACT(ISODOW FROM NEW.fecha) IN (6, 7) THEN
        RAISE EXCEPTION 'No se programan audiencias en fin de semana (%)', NEW.fecha
            USING ERRCODE = 'check_violation';
    END IF;
    RETURN NEW;
END $$;

CREATE TRIGGER trg_audiencia_habil
    BEFORE INSERT OR UPDATE OF fecha ON audiencia
    FOR EACH ROW EXECUTE FUNCTION fn_audiencia_habil();

-- ---------------------------------------------------------------------
-- 3. Auditoría del estado del asunto
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_bitacora_estado() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
BEGIN
    INSERT INTO bitacora_asunto (id_asunto, estado_anterior, estado_nuevo)
    VALUES (NEW.id_asunto, OLD.estado, NEW.estado);
    RETURN NEW;
END $$;

CREATE TRIGGER trg_asunto_bitacora
    AFTER UPDATE OF estado ON asunto
    FOR EACH ROW
    WHEN (OLD.estado IS DISTINCT FROM NEW.estado)
    EXECUTE FUNCTION fn_bitacora_estado();

-- ---------------------------------------------------------------------
-- 4. Dato derivado: número de actuaciones del asunto
-- ---------------------------------------------------------------------
CREATE FUNCTION fn_total_actuaciones() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp AS $$
BEGIN
    IF TG_OP = 'INSERT' THEN
        UPDATE asunto SET total_actuaciones = total_actuaciones + 1
         WHERE id_asunto = NEW.id_asunto;
    ELSE
        UPDATE asunto SET total_actuaciones = total_actuaciones - 1
         WHERE id_asunto = OLD.id_asunto;
    END IF;
    RETURN NULL;
END $$;

CREATE TRIGGER trg_actuacion_total
    AFTER INSERT OR DELETE ON actuacion
    FOR EACH ROW EXECUTE FUNCTION fn_total_actuaciones();

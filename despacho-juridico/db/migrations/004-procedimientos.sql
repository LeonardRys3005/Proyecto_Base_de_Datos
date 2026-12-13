-- =====================================================================
-- 004-procedimientos.sql  (Práctica 9-12, ejercicios 4.3 y 4.4)
-- Tres procedimientos almacenados. Los tres son SECURITY DEFINER: se
-- ejecutan con los privilegios de su dueño (administración): el rol de la
-- aplicación puede dar de alta asuntos, actuaciones y cierres a través de
-- ellos, con sus validaciones, aunque no tenga permiso de DELETE ni de
-- escritura sobre la bitácora (que alimentan los disparadores).
-- Cada uno hace todas sus escrituras en la transacción de quien lo llama:
-- si algo falla, no queda nada a medias.
-- =====================================================================

-- ---------------------------------------------------------------------
-- registrar_asunto: da de alta un asunto nuevo con su juicio, su cliente,
-- su teléfono y su abogado responsable, o no da de alta nada.
-- ---------------------------------------------------------------------
CREATE PROCEDURE registrar_asunto(
    p_id_juzgado      INTEGER,
    p_num_expediente  VARCHAR,
    p_materia         VARCHAR,
    p_tipo            VARCHAR,          -- tipo_accion (civil) o tipo_tramite (familiar)
    p_monto           NUMERIC,          -- solo civil; NULL si no aplica
    p_hay_menores     BOOLEAN,          -- solo familiar
    p_cliente         VARCHAR,
    p_tipo_persona    VARCHAR,          -- 'fisica' | 'moral'
    p_identificador   VARCHAR,          -- CURP (física) o RFC (moral)
    p_representante   VARCHAR,          -- solo moral
    p_rol_procesal    VARCHAR,
    p_cedula          VARCHAR,          -- abogado responsable
    p_telefono        VARCHAR DEFAULT NULL,
    INOUT p_id_asunto INTEGER DEFAULT NULL
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_id_parte INTEGER;
    v_id_rol   SMALLINT;
BEGIN
    IF p_materia NOT IN ('civil', 'familiar') THEN
        RAISE EXCEPTION 'Materia inválida: % (use civil o familiar)', p_materia
            USING ERRCODE = 'invalid_parameter_value';
    END IF;
    IF NOT EXISTS (SELECT 1 FROM abogado WHERE cedula = p_cedula) THEN
        RAISE EXCEPTION 'No existe el abogado con cédula %', p_cedula
            USING ERRCODE = 'foreign_key_violation';
    END IF;

    INSERT INTO asunto (id_juzgado, num_expediente, materia)
    VALUES (p_id_juzgado, p_num_expediente, p_materia)
    RETURNING id_asunto INTO p_id_asunto;

    IF p_materia = 'civil' THEN
        INSERT INTO juicio_civil (id_asunto, tipo_accion, monto_reclamado)
        VALUES (p_id_asunto, p_tipo, p_monto);
    ELSE
        INSERT INTO juicio_familiar (id_asunto, tipo_tramite, hay_menores)
        VALUES (p_id_asunto, p_tipo, COALESCE(p_hay_menores, FALSE));
    END IF;

    -- Si el cliente ya existe (misma CURP o RFC) se reutiliza.
    IF p_tipo_persona = 'fisica' THEN
        SELECT id_parte INTO v_id_parte FROM persona_fisica WHERE curp = p_identificador;
    ELSIF p_tipo_persona = 'moral' THEN
        SELECT id_parte INTO v_id_parte FROM persona_moral WHERE rfc = p_identificador;
    ELSE
        RAISE EXCEPTION 'tipo_persona inválido: %', p_tipo_persona
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    IF v_id_parte IS NULL THEN
        INSERT INTO parte (tipo_persona, nombre_razon_social)
        VALUES (p_tipo_persona, p_cliente)
        RETURNING id_parte INTO v_id_parte;
        IF p_tipo_persona = 'fisica' THEN
            INSERT INTO persona_fisica (id_parte, curp) VALUES (v_id_parte, p_identificador);
        ELSE
            INSERT INTO persona_moral (id_parte, rfc, representante_legal)
            VALUES (v_id_parte, p_identificador, COALESCE(p_representante, p_cliente));
        END IF;
        IF p_telefono IS NOT NULL THEN
            INSERT INTO telefono_parte (id_parte, telefono) VALUES (v_id_parte, p_telefono);
        END IF;
    END IF;

    INSERT INTO intervencion (id_asunto, id_parte, rol_procesal, es_cliente)
    VALUES (p_id_asunto, v_id_parte, p_rol_procesal, TRUE);

    SELECT id_rol INTO v_id_rol FROM rol WHERE nombre_rol = 'Responsable';
    INSERT INTO participacion (id_asunto, cedula, id_rol)
    VALUES (p_id_asunto, p_cedula, v_id_rol);
END $$;

-- ---------------------------------------------------------------------
-- registrar_actuacion: numera la actuación, la inserta y, si se pide,
-- crea el término que de ella se deriva.
-- ---------------------------------------------------------------------
CREATE PROCEDURE registrar_actuacion(
    p_id_asunto     INTEGER,
    p_tipo          VARCHAR,
    p_fecha         DATE,
    p_descripcion   TEXT    DEFAULT NULL,
    p_dias_termino  INTEGER DEFAULT NULL
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_estado VARCHAR(12);
    v_no     INTEGER;
BEGIN
    SELECT estado INTO v_estado FROM asunto WHERE id_asunto = p_id_asunto FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El asunto % no existe', p_id_asunto
            USING ERRCODE = 'no_data_found';
    END IF;
    IF v_estado <> 'activo' THEN
        RAISE EXCEPTION 'El asunto % está % y no admite actuaciones', p_id_asunto, v_estado
            USING ERRCODE = 'check_violation';
    END IF;
    IF p_dias_termino IS NOT NULL AND p_dias_termino <= 0 THEN
        RAISE EXCEPTION 'Los días de término deben ser positivos (recibido %)', p_dias_termino
            USING ERRCODE = 'invalid_parameter_value';
    END IF;

    SELECT COALESCE(MAX(no_actuacion), 0) + 1 INTO v_no
      FROM actuacion WHERE id_asunto = p_id_asunto;

    INSERT INTO actuacion (id_asunto, no_actuacion, fecha, tipo, descripcion)
    VALUES (p_id_asunto, v_no, p_fecha, p_tipo, p_descripcion);

    IF p_dias_termino IS NOT NULL THEN
        INSERT INTO termino (id_asunto, no_actuacion, no_termino, fecha_vencimiento)
        VALUES (p_id_asunto, v_no, 1, p_fecha + p_dias_termino);
    END IF;
END $$;

-- ---------------------------------------------------------------------
-- cerrar_asunto: pasa un asunto activo o suspendido a concluido o
-- archivado, solo si no quedan términos sin cumplir.
-- ---------------------------------------------------------------------
CREATE PROCEDURE cerrar_asunto(p_id_asunto INTEGER, p_estado_final VARCHAR)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
    v_pendientes INTEGER;
BEGIN
    IF p_estado_final NOT IN ('concluido', 'archivado') THEN
        RAISE EXCEPTION 'Estado final inválido: % (use concluido o archivado)', p_estado_final
            USING ERRCODE = 'invalid_parameter_value';
    END IF;
    PERFORM 1 FROM asunto WHERE id_asunto = p_id_asunto FOR UPDATE;
    IF NOT FOUND THEN
        RAISE EXCEPTION 'El asunto % no existe', p_id_asunto USING ERRCODE = 'no_data_found';
    END IF;
    SELECT COUNT(*) INTO v_pendientes
      FROM termino WHERE id_asunto = p_id_asunto AND NOT cumplido;
    IF v_pendientes > 0 THEN
        RAISE EXCEPTION 'El asunto % tiene % término(s) sin cumplir', p_id_asunto, v_pendientes
            USING ERRCODE = 'check_violation';
    END IF;
    UPDATE asunto SET estado = p_estado_final WHERE id_asunto = p_id_asunto;
END $$;

-- Nadie ejecuta nada por defecto: los permisos se otorgan en 006.
REVOKE ALL ON PROCEDURE registrar_asunto(INTEGER, VARCHAR, VARCHAR, VARCHAR, NUMERIC, BOOLEAN,
    VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, INTEGER) FROM PUBLIC;
REVOKE ALL ON PROCEDURE registrar_actuacion(INTEGER, VARCHAR, DATE, TEXT, INTEGER) FROM PUBLIC;
REVOKE ALL ON PROCEDURE cerrar_asunto(INTEGER, VARCHAR) FROM PUBLIC;

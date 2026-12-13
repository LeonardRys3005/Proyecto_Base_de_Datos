-- Funciones auxiliares de las pruebas (viven solo en la sesión: pg_temp).
-- espera_error: ejecuta una sentencia que DEBE fallar con el SQLSTATE dado,
-- muestra el mensaje del gestor y deja la base como estaba.
CREATE PROCEDURE pg_temp.espera_error(p_sql TEXT, p_sqlstate TEXT)
LANGUAGE plpgsql AS $$
BEGIN
    BEGIN
        EXECUTE p_sql;
    EXCEPTION WHEN OTHERS THEN
        IF SQLSTATE = p_sqlstate THEN
            RAISE NOTICE 'RECHAZADO [%] %', SQLSTATE, SQLERRM;
            RETURN;
        END IF;
        RAISE EXCEPTION 'ERROR INESPERADO [%] % (se esperaba %)', SQLSTATE, SQLERRM, p_sqlstate;
    END;
    RAISE EXCEPTION 'FALLA: se esperaba el error % y la sentencia se ejecutó: %', p_sqlstate, p_sql;
END $$;

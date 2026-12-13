-- =====================================================================
-- 006-roles-y-permisos.sql  (Práctica 4, ejercicio 1.6; Práctica 9-12, 4.4)
-- Se ejecuta con psql -v app_pass=... -v consulta_pass=... -v admin_pass=...
-- Las contraseñas llegan por variables de entorno (ver .env.example),
-- nunca están escritas en el repositorio.
--
--   despacho_admin    dueño de los objetos; aplica migraciones.
--   despacho_app      lo usan la aplicación web y el script de carga.
--                     Lee todo; escribe solo en lo que la carga necesita;
--                     el resto lo hace por procedimientos SECURITY DEFINER.
--   despacho_consulta solo lee: catálogos y vistas, nada con datos
--                     personales.
-- =====================================================================

SELECT format('CREATE ROLE despacho_admin LOGIN PASSWORD %L', :'admin_pass')
 WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'despacho_admin') \gexec
SELECT format('CREATE ROLE despacho_app LOGIN PASSWORD %L', :'app_pass')
 WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'despacho_app') \gexec
SELECT format('CREATE ROLE despacho_consulta LOGIN PASSWORD %L', :'consulta_pass')
 WHERE NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'despacho_consulta') \gexec

-- Si el rol ya existía (la base se recrea, los roles no), se actualiza la contraseña.
SELECT format('ALTER ROLE despacho_app PASSWORD %L', :'app_pass') \gexec
SELECT format('ALTER ROLE despacho_consulta PASSWORD %L', :'consulta_pass') \gexec

-- Punto de partida: nadie toca nada que no se le haya dado.
REVOKE ALL ON SCHEMA public FROM PUBLIC;
GRANT USAGE ON SCHEMA public TO despacho_app, despacho_consulta;
SELECT format('REVOKE ALL ON DATABASE %I FROM PUBLIC', current_database()) \gexec
SELECT format('GRANT CONNECT, TEMPORARY ON DATABASE %I TO despacho_app', current_database()) \gexec
SELECT format('GRANT CONNECT ON DATABASE %I TO despacho_consulta', current_database()) \gexec

-- ---- despacho_app ---------------------------------------------------
GRANT SELECT ON ALL TABLES IN SCHEMA public TO despacho_app;
-- La carga masiva inserta (y completa) en las tablas de datos. No borra.
GRANT INSERT, UPDATE ON
    juzgado, abogado, rol, parte, persona_fisica, persona_moral,
    telefono_parte, correo_parte, asunto, juicio_civil, juicio_familiar,
    intervencion, participacion, actuacion, termino, audiencia
  TO despacho_app;
-- Los identificadores generados necesitan que la carga reajuste sus secuencias.
GRANT USAGE, UPDATE ON ALL SEQUENCES IN SCHEMA public TO despacho_app;
-- La aplicación web registra y cierra asuntos solo por procedimientos.
GRANT EXECUTE ON PROCEDURE
    registrar_asunto(INTEGER, VARCHAR, VARCHAR, VARCHAR, NUMERIC, BOOLEAN,
        VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, VARCHAR, INTEGER),
    registrar_actuacion(INTEGER, VARCHAR, DATE, TEXT, INTEGER),
    cerrar_asunto(INTEGER, VARCHAR)
  TO despacho_app;

-- ---- despacho_consulta ----------------------------------------------
GRANT SELECT ON juzgado, abogado, rol,
    v_agenda_audiencias, v_asunto_resumen, v_asuntos_activos, v_terminos_pendientes
  TO despacho_consulta;

-- ---- despacho_admin -------------------------------------------------
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO despacho_admin;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO despacho_admin;

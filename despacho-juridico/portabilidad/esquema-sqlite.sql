-- Práctica 9-12, ejercicio 2.3: el esquema del despacho llevado a SQLite 3.
-- Cada cambio respecto de PostgreSQL está marcado con  -- [CAMBIO n]  y explicado en portabilidad.md.
PRAGMA foreign_keys = ON;                                   -- [CAMBIO 1] SQLite no valida claves foráneas si no se pide

CREATE TABLE juzgado (
    id_juzgado INTEGER PRIMARY KEY AUTOINCREMENT,           -- [CAMBIO 2] sin GENERATED ... AS IDENTITY
    nombre     TEXT NOT NULL UNIQUE,                        -- [CAMBIO 3] VARCHAR(n) -> TEXT (el largo no se impone)
    alcaldia   TEXT NOT NULL,
    domicilio  TEXT NOT NULL,
    CHECK (length(nombre) <= 120)
);
CREATE TABLE abogado (
    cedula TEXT PRIMARY KEY,
    nombre TEXT NOT NULL CHECK (length(trim(nombre)) >= 3),
    especialidad TEXT,
    CHECK (length(cedula) BETWEEN 7 AND 8 AND cedula NOT GLOB '*[^0-9]*')   -- [CAMBIO 4] sin operador ~ (regex): GLOB
);
CREATE TABLE rol (
    id_rol INTEGER PRIMARY KEY AUTOINCREMENT,
    nombre_rol TEXT NOT NULL UNIQUE
);
CREATE TABLE parte (
    id_parte INTEGER PRIMARY KEY AUTOINCREMENT,
    tipo_persona TEXT NOT NULL CHECK (tipo_persona IN ('fisica', 'moral')),
    nombre_razon_social TEXT NOT NULL CHECK (length(trim(nombre_razon_social)) >= 2),
    calle_numero TEXT, colonia TEXT,
    codigo_postal TEXT CHECK (codigo_postal IS NULL OR (length(codigo_postal) = 5 AND codigo_postal NOT GLOB '*[^0-9]*')),
    UNIQUE (id_parte, tipo_persona),
    CHECK ((calle_numero IS NULL) = (colonia IS NULL) AND (colonia IS NULL) = (codigo_postal IS NULL))
);
CREATE TABLE persona_fisica (
    id_parte INTEGER PRIMARY KEY,
    tipo_persona TEXT NOT NULL DEFAULT 'fisica' CHECK (tipo_persona = 'fisica'),
    curp TEXT UNIQUE CHECK (curp IS NULL OR (length(curp) = 18
         AND substr(curp,1,4) NOT GLOB '*[^A-Z]*' AND substr(curp,5,6) NOT GLOB '*[^0-9]*'
         AND substr(curp,11,1) IN ('H','M') AND substr(curp,12,5) NOT GLOB '*[^A-Z]*'
         AND substr(curp,17,1) NOT GLOB '*[^A-Z0-9]*' AND substr(curp,18,1) NOT GLOB '*[^0-9]*')),
    fecha_nacimiento TEXT CHECK (fecha_nacimiento IS NULL OR fecha_nacimiento >= '1900-01-01'),   -- [CAMBIO 5] DATE -> TEXT ISO-8601
    FOREIGN KEY (id_parte, tipo_persona) REFERENCES parte (id_parte, tipo_persona) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE persona_moral (
    id_parte INTEGER PRIMARY KEY,
    tipo_persona TEXT NOT NULL DEFAULT 'moral' CHECK (tipo_persona = 'moral'),
    rfc TEXT UNIQUE CHECK (rfc IS NULL OR length(rfc) = 12),
    representante_legal TEXT NOT NULL,
    FOREIGN KEY (id_parte, tipo_persona) REFERENCES parte (id_parte, tipo_persona) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE telefono_parte (
    id_parte INTEGER NOT NULL, telefono TEXT NOT NULL CHECK (length(telefono) = 10 AND telefono NOT GLOB '*[^0-9]*'),
    PRIMARY KEY (id_parte, telefono),
    FOREIGN KEY (id_parte) REFERENCES parte (id_parte) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE correo_parte (
    id_parte INTEGER NOT NULL, correo TEXT NOT NULL CHECK (correo LIKE '_%@_%.__%' AND correo NOT LIKE '% %'),
    PRIMARY KEY (id_parte, correo),
    FOREIGN KEY (id_parte) REFERENCES parte (id_parte) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE asunto (
    id_asunto INTEGER PRIMARY KEY AUTOINCREMENT,
    id_juzgado INTEGER NOT NULL,
    num_expediente TEXT NOT NULL,
    fecha_inicio TEXT NOT NULL DEFAULT (date('now')) CHECK (fecha_inicio >= '2000-01-01'),        -- [CAMBIO 5]
    estado TEXT NOT NULL DEFAULT 'activo' CHECK (estado IN ('activo', 'suspendido', 'concluido', 'archivado')),
    materia TEXT NOT NULL CHECK (materia IN ('civil', 'familiar')),
    total_actuaciones INTEGER NOT NULL DEFAULT 0 CHECK (total_actuaciones >= 0),
    UNIQUE (id_juzgado, num_expediente), UNIQUE (id_asunto, materia),
    FOREIGN KEY (id_juzgado) REFERENCES juzgado (id_juzgado) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE TABLE juicio_civil (
    id_asunto INTEGER PRIMARY KEY, materia TEXT NOT NULL DEFAULT 'civil' CHECK (materia = 'civil'),
    tipo_accion TEXT NOT NULL, monto_reclamado NUMERIC CHECK (monto_reclamado IS NULL OR monto_reclamado > 0),
    FOREIGN KEY (id_asunto, materia) REFERENCES asunto (id_asunto, materia) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE juicio_familiar (
    id_asunto INTEGER PRIMARY KEY, materia TEXT NOT NULL DEFAULT 'familiar' CHECK (materia = 'familiar'),
    tipo_tramite TEXT NOT NULL, hay_menores INTEGER NOT NULL DEFAULT 0 CHECK (hay_menores IN (0, 1)),   -- [CAMBIO 6] BOOLEAN -> INTEGER 0/1
    FOREIGN KEY (id_asunto, materia) REFERENCES asunto (id_asunto, materia) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE intervencion (
    id_asunto INTEGER NOT NULL, id_parte INTEGER NOT NULL,
    rol_procesal TEXT NOT NULL CHECK (rol_procesal IN ('actor', 'demandado', 'tercero')),
    es_cliente INTEGER NOT NULL DEFAULT 0 CHECK (es_cliente IN (0, 1)),
    PRIMARY KEY (id_asunto, id_parte),
    FOREIGN KEY (id_asunto) REFERENCES asunto (id_asunto) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (id_parte) REFERENCES parte (id_parte) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE TABLE participacion (
    id_asunto INTEGER NOT NULL, cedula TEXT NOT NULL, id_rol INTEGER NOT NULL,
    PRIMARY KEY (id_asunto, cedula, id_rol),
    FOREIGN KEY (id_asunto) REFERENCES asunto (id_asunto) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (cedula) REFERENCES abogado (cedula) ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (id_rol) REFERENCES rol (id_rol) ON DELETE RESTRICT ON UPDATE CASCADE
);
CREATE TABLE actuacion (
    id_asunto INTEGER NOT NULL, no_actuacion INTEGER NOT NULL CHECK (no_actuacion > 0),
    fecha TEXT NOT NULL CHECK (fecha >= '2000-01-01'),
    tipo TEXT NOT NULL CHECK (tipo IN ('demanda','contestacion','acuerdo','promocion','notificacion','audiencia','sentencia','recurso')),
    descripcion TEXT,
    PRIMARY KEY (id_asunto, no_actuacion),
    FOREIGN KEY (id_asunto) REFERENCES asunto (id_asunto) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE termino (
    id_asunto INTEGER NOT NULL, no_actuacion INTEGER NOT NULL, no_termino INTEGER NOT NULL CHECK (no_termino > 0),
    fecha_vencimiento TEXT NOT NULL CHECK (fecha_vencimiento >= '2000-01-01'), cumplido INTEGER NOT NULL DEFAULT 0 CHECK (cumplido IN (0, 1)),
    PRIMARY KEY (id_asunto, no_actuacion, no_termino),
    FOREIGN KEY (id_asunto, no_actuacion) REFERENCES actuacion (id_asunto, no_actuacion) ON DELETE CASCADE ON UPDATE CASCADE
);
CREATE TABLE audiencia (
    id_audiencia INTEGER PRIMARY KEY AUTOINCREMENT, id_asunto INTEGER NOT NULL, cedula TEXT NOT NULL, id_rol INTEGER NOT NULL,
    fecha TEXT NOT NULL, hora TEXT NOT NULL CHECK (hora BETWEEN '08:00' AND '18:00'), sala TEXT NOT NULL, resultado TEXT,
    UNIQUE (cedula, fecha, hora),
    FOREIGN KEY (id_asunto) REFERENCES asunto (id_asunto) ON DELETE CASCADE ON UPDATE CASCADE,
    FOREIGN KEY (id_asunto, cedula, id_rol) REFERENCES participacion (id_asunto, cedula, id_rol) ON DELETE NO ACTION ON UPDATE CASCADE
);

-- [CAMBIO 7] Disparador: SQLite no tiene PL/pgSQL; la regla va en el WHEN y el error se levanta con RAISE(ABORT, ...)
CREATE TRIGGER trg_audiencia_habil BEFORE INSERT ON audiencia
WHEN strftime('%w', NEW.fecha) IN ('0', '6')
BEGIN
    SELECT RAISE(ABORT, 'No se programan audiencias en fin de semana');
END;

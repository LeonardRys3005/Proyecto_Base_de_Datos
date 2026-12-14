-- Esquema PostgreSQL que asume lambda_function.py
-- Si ya tienes tablas con otros nombres, ajusta las consultas del Lambda o crea vistas.

CREATE TABLE IF NOT EXISTS odontologos (
  id_odontologo serial PRIMARY KEY,
  nombre        varchar(150) NOT NULL
);

CREATE TABLE IF NOT EXISTS pacientes (
  id_paciente       serial PRIMARY KEY,
  numero_expediente varchar(30)  NOT NULL UNIQUE,
  nombre_completo   varchar(150) NOT NULL,
  fecha_nacimiento  date         NOT NULL
);

CREATE TABLE IF NOT EXISTS antecedentes_patologicos (
  id_antecedente    serial PRIMARY KEY,
  id_paciente       int NOT NULL REFERENCES pacientes ON DELETE CASCADE,
  descripcion       varchar(255) NOT NULL,
  fecha_diagnostico date
);

-- La relación paciente <-> odontólogo se da por las consultas
CREATE TABLE IF NOT EXISTS consultas (
  id_consulta     serial PRIMARY KEY,
  id_paciente     int NOT NULL REFERENCES pacientes,
  id_odontologo   int NOT NULL REFERENCES odontologos,
  fecha_consulta  date NOT NULL DEFAULT CURRENT_DATE,
  motivo_consulta varchar(255) NOT NULL
);
CREATE INDEX IF NOT EXISTS ix_consultas_od_pac ON consultas (id_odontologo, id_paciente);

CREATE TABLE IF NOT EXISTS citas (
  id_cita       serial PRIMARY KEY,
  id_odontologo int NOT NULL REFERENCES odontologos,
  id_paciente   int NOT NULL REFERENCES pacientes,
  fecha_inicio  timestamp NOT NULL,
  duracion_min  int NOT NULL CHECK (duracion_min BETWEEN 5 AND 720),
  motivo        varchar(255) NOT NULL,
  notas         varchar(1000),
  estado        varchar(20) NOT NULL DEFAULT 'programada'
                CHECK (estado IN ('programada','confirmada','completada','cancelada','no_asistio'))
);
CREATE INDEX IF NOT EXISTS ix_citas_od_fecha ON citas (id_odontologo, fecha_inicio);

CREATE TABLE IF NOT EXISTS horarios_odontologo (
  id_horario    serial PRIMARY KEY,
  id_odontologo int NOT NULL REFERENCES odontologos,
  dia_semana    int NOT NULL CHECK (dia_semana BETWEEN 1 AND 7),  -- 1=lunes ... 7=domingo
  hora_inicio   time NOT NULL,
  hora_fin      time NOT NULL,
  CHECK (hora_inicio < hora_fin)
);

CREATE TABLE IF NOT EXISTS bloqueos_agenda (
  id_bloqueo    serial PRIMARY KEY,
  id_odontologo int NOT NULL REFERENCES odontologos,
  fecha_inicio  timestamp NOT NULL,
  fecha_fin     timestamp NOT NULL,
  motivo        varchar(255),
  CHECK (fecha_fin > fecha_inicio)
);

CREATE TABLE IF NOT EXISTS indices_higiene (
  id_indice        serial PRIMARY KEY,
  id_odontologo    int NOT NULL REFERENCES odontologos,
  id_paciente      int NOT NULL REFERENCES pacientes,
  fecha_evaluacion date NOT NULL,
  observaciones    varchar(500),
  di_s             numeric(4,2) NOT NULL,
  ci_s             numeric(4,2) NOT NULL,
  ohi_s            numeric(4,2) NOT NULL,
  clasificacion    varchar(10)  NOT NULL
);

CREATE TABLE IF NOT EXISTS indice_higiene_piezas (
  id_indice int NOT NULL REFERENCES indices_higiene ON DELETE CASCADE,
  pieza     int NOT NULL CHECK (pieza IN (16,11,26,36,31,46)),
  residuos  int NOT NULL CHECK (residuos BETWEEN 0 AND 3),
  calculo   int NOT NULL CHECK (calculo  BETWEEN 0 AND 3),
  PRIMARY KEY (id_indice, pieza)
);

-- Odontólogo de prueba (el front usa id 1 por defecto)
INSERT INTO odontologos (nombre) SELECT 'Dr. Demo' WHERE NOT EXISTS (SELECT 1 FROM odontologos);

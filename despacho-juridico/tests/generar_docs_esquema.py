#!/usr/bin/env python3
"""Genera docs/dominios.md (Práctica 4, 1.1-1.2) y docs/referencias.md (Práctica 5, 2.1-2.2) desde el catálogo."""
import os, psycopg2
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
cur = psycopg2.connect("").cursor()

REGLAS = {
 "ck_juzgado_alcaldia": "Los juzgados del despacho están en la CDMX: solo las 16 alcaldías.",
 "uq_juzgado_nombre": "Dos juzgados no se llaman igual.",
 "ck_abogado_cedula": "La cédula profesional tiene 7 u 8 dígitos.", "ck_abogado_nombre": "Un abogado tiene un nombre real (≥ 3 caracteres).",
 "uq_rol_nombre": "No hay dos roles con el mismo nombre.",
 "ck_parte_cp": "El código postal tiene 5 dígitos.", "ck_parte_domicilio_completo": "El domicilio se captura completo (calle, colonia, CP) o no se captura. ENTRE COLUMNAS.",
 "ck_parte_nombre": "Una parte tiene nombre o razón social.", "ck_parte_tipo": "Una parte es física o moral (discriminador de la jerarquía).",
 "uq_parte_tipo": "Permite que cada subtipo apunte al supertipo con su tipo (evita que una parte sea física y moral).",
 "ck_persona_fisica_curp": "Formato de CURP (18 caracteres: 4 letras, 6 dígitos, H/M, 5 letras, 1 alfanumérico, 1 dígito).",
 "ck_persona_fisica_nacimiento": "Nadie nació antes de 1900.", "ck_persona_fisica_tipo": "Una persona física tiene tipo 'fisica'.",
 "uq_persona_fisica_curp": "Una CURP identifica a una sola persona.",
 "ck_persona_moral_rfc": "Formato de RFC de persona moral (12 caracteres).", "ck_persona_moral_tipo": "Una persona moral tiene tipo 'moral'.",
 "uq_persona_moral_rfc": "Un RFC identifica a una sola empresa.",
 "ck_telefono_parte": "Teléfono de 10 dígitos.", "ck_correo_parte": "El correo tiene arroba, dominio y punto, sin espacios.",
 "ck_asunto_estado": "Un asunto está activo, suspendido, concluido o archivado.", "ck_asunto_fecha_inicio": "No se manejan expedientes anteriores al año 2000.",
 "ck_asunto_materia": "La materia es civil o familiar.", "ck_asunto_total_actuaciones": "El contador derivado nunca es negativo.",
 "uq_asunto_expediente": "Un número de expediente es único dentro de su juzgado (UNIQUE compuesta).",
 "uq_asunto_materia": "Permite que cada subtipo de juicio apunte al asunto con su materia.",
 "ck_juicio_civil_materia": "Un juicio civil solo cuelga de un asunto civil.", "ck_juicio_civil_monto": "El monto reclamado, si existe, es positivo.",
 "ck_juicio_familiar_materia": "Un juicio familiar solo cuelga de un asunto familiar.",
 "ck_intervencion_rol": "El rol procesal es actor, demandado o tercero.",
 "ck_actuacion_fecha": "Fecha de actuación dentro de un rango razonable.", "ck_actuacion_numero": "La numeración de actuaciones empieza en 1.",
 "ck_actuacion_tipo": "El tipo de actuación pertenece a un catálogo cerrado de 8 valores.",
 "ck_termino_fecha": "Fecha de vencimiento dentro de un rango razonable.", "ck_termino_numero": "La numeración de términos empieza en 1.",
 "ck_audiencia_hora": "Los juzgados atienden de 8:00 a 18:00.", "uq_audiencia_horario": "Un abogado no puede tener dos audiencias a la misma fecha y hora (UNIQUE compuesta).",
 "ck_bitacora_cambio": "La bitácora solo registra cambios reales de estado.",
}
FKS = {  # nombre: (relación del modelo EER, justificación de la acción)
 "fk_actuacion_asunto": ("Asunto tiene Actuación (entidad débil)", "CASCADE: una actuación no tiene sentido sin su expediente."),
 "fk_asunto_juzgado": ("Juzgado conoce Asunto (1:N)", "RESTRICT: un juzgado con expedientes no puede desaparecer; ON UPDATE CASCADE por si cambia su clave."),
 "fk_audiencia_asunto": ("Asunto programa Audiencia (1:N)", "CASCADE: sin expediente no hay audiencia que atender."),
 "fk_audiencia_participacion": ("Audiencia la atiende quien participa (agregación)", "NO ACTION: se rechaza quitar a un abogado de un asunto si aún tiene audiencias; se evalúa al final de la sentencia para que borrar el asunto completo sí funcione."),
 "fk_correo_parte_parte": ("Parte tiene Correo (atributo multivaluado)", "CASCADE: el correo es parte de la persona."),
 "fk_intervencion_asunto": ("Parte interviene en Asunto (N:M), lado asunto", "CASCADE: la intervención es una fila de la relación N:M."),
 "fk_intervencion_parte": ("Parte interviene en Asunto (N:M), lado parte", "RESTRICT: no se borra a una persona que figura en un expediente (historia jurídica)."),
 "fk_juicio_civil_asunto": ("Asunto → Juicio civil (jerarquía)", "CASCADE: el subtipo no vive sin su supertipo."),
 "fk_juicio_familiar_asunto": ("Asunto → Juicio familiar (jerarquía)", "CASCADE: el subtipo no vive sin su supertipo."),
 "fk_participacion_abogado": ("Abogado participa (ternaria), lado abogado", "RESTRICT: un abogado con asuntos no se borra; se le da de baja lógica."),
 "fk_participacion_asunto": ("Abogado participa (ternaria), lado asunto", "CASCADE: la participación es una fila de la relación."),
 "fk_participacion_rol": ("Abogado participa (ternaria), lado rol", "RESTRICT: no se borra un rol en uso."),
 "fk_persona_fisica_parte": ("Parte → Persona física (jerarquía)", "CASCADE: el subtipo no vive sin su supertipo."),
 "fk_persona_moral_parte": ("Parte → Persona moral (jerarquía)", "CASCADE: el subtipo no vive sin su supertipo."),
 "fk_telefono_parte_parte": ("Parte tiene Teléfono (atributo multivaluado)", "CASCADE: el teléfono es parte de la persona."),
 "fk_termino_actuacion": ("Actuación genera Término (entidad débil)", "CASCADE: un término no existe sin la actuación que lo origina."),
}
ACC = {"a": "NO ACTION", "r": "RESTRICT", "c": "CASCADE", "n": "SET NULL", "d": "SET DEFAULT"}

cur.execute("""SELECT c.table_name, c.column_name, c.data_type, c.character_maximum_length, c.numeric_precision, c.numeric_scale,
                      c.is_nullable, c.column_default, c.is_identity
                 FROM information_schema.columns c JOIN information_schema.tables t USING (table_schema, table_name)
                WHERE c.table_schema='public' AND t.table_type='BASE TABLE' ORDER BY c.table_name, c.ordinal_position""")
md = ["# Práctica 4 · Dominios y restricciones del proyecto propio (despacho jurídico)\n",
      "Generado desde el catálogo de PostgreSQL con `python3 tests/generar_docs_esquema.py`, por lo que **siempre coincide con la base real**.\n",
      "## 1.1 Tipos de dato\n", "| Tabla | Columna | Tipo | ¿Admite NULL? | Valor por omisión |", "|---|---|---|---|---|"]
for t, c, tipo, ln, pr, sc, nul, d, ident in cur.fetchall():
    ty = {"character varying": f"VARCHAR({ln})", "character": f"CHAR({ln})", "numeric": f"NUMERIC({pr},{sc})" if pr else "NUMERIC",
          "integer": "INTEGER", "smallint": "SMALLINT", "bigint": "BIGINT", "date": "DATE", "boolean": "BOOLEAN", "text": "TEXT",
          "time without time zone": "TIME", "timestamp with time zone": "TIMESTAMPTZ", "name": "NAME"}.get(tipo, tipo)
    md.append(f"| {t} | {c} | {ty}{' · IDENTITY' if ident == 'YES' else ''} | {'sí' if nul == 'YES' else 'no'} | {'' if d is None else '`'+d+'`'} |")
md += ["", "### Decisiones de tipo",
 "- **Montos:** `NUMERIC(14,2)` (`monto_reclamado`): exacto, nunca `REAL`/`FLOAT`, porque en dinero 0.1 + 0.2 debe dar 0.3.",
 "- **Fechas y horas:** `DATE` para fechas (sin hora: un término vence un día), `TIME` para la hora de audiencia, `TIMESTAMPTZ` solo en la bitácora (momento exacto con zona).",
 "- **Identificadores:** `INTEGER GENERATED BY DEFAULT AS IDENTITY` (estándar SQL) en lugar de `SERIAL`; la cédula profesional es `VARCHAR(8)` porque es un identificador, no un número (no se suma y podría llevar ceros).",
 "- **Texto de longitud fija:** `CHAR(5)` para el código postal y `CHAR(18)` para la CURP; el resto `VARCHAR(n)` con la longitud que cabe en el dominio real.",
 "- **Booleanos:** `BOOLEAN` (`es_cliente`, `hay_menores`, `cumplido`) en lugar de `CHAR(1)` o enteros 0/1.",
 "- **CREATE DOMAIN / ENUM:** se evaluaron para `cedula` (aparece en `abogado`, `participacion` y `audiencia`) y para los estados. **No se aplicaron**: cada lista de valores se usa en una sola tabla (un `CHECK` basta) y convertir las columnas de clave foránea a un dominio obliga a reescribir tablas pobladas sin ganancia real. Si la cédula cambiara de formato, un `CREATE DOMAIN cedula_t` evitaría tocar tres `CHECK`; es la mejora propuesta.",
 "", "## 1.2 Restricciones CHECK y UNIQUE y la regla que protege cada una\n", "| Tabla | Restricción | Tipo | Regla del dominio |", "|---|---|---|---|"]
cur.execute("""SELECT conrelid::regclass::text, conname, contype FROM pg_constraint
                WHERE connamespace='public'::regnamespace AND contype IN ('c','u') ORDER BY 1, 2""")
n = 0
for t, nom, tp in cur.fetchall():
    md.append(f"| {t} | `{nom}` | {'CHECK' if tp == 'c' else 'UNIQUE'} | {REGLAS[nom]} |"); n += 1
md += ["", f"Son **{n}** restricciones CHECK o UNIQUE (el ejercicio pide al menos 10). Además hay `NOT NULL` en todo atributo sin el que la fila no tiene sentido y en todas las claves foráneas (la cardinalidad mínima de cada relación es 1), y `DEFAULT` en `estado` (`'activo'`), `fecha_inicio` (`CURRENT_DATE`), `es_cliente` y `cumplido` (`FALSE`), `hay_menores` (`FALSE`) y `total_actuaciones` (`0`)."]
open(f"{R}/docs/dominios.md", "w", encoding="utf-8").write("\n".join(md) + "\n")

cur.execute("""SELECT c.conname, c.conrelid::regclass::text, c.confrelid::regclass::text, c.confdeltype, c.confupdtype,
                      (SELECT string_agg(a.attname, ', ' ORDER BY k.ord) FROM unnest(c.conkey) WITH ORDINALITY k(n, ord) JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = k.n),
                      (SELECT string_agg(a.attname, ', ' ORDER BY k.ord) FROM unnest(c.confkey) WITH ORDINALITY k(n, ord) JOIN pg_attribute a ON a.attrelid = c.confrelid AND a.attnum = k.n),
                      (SELECT bool_or(NOT a.attnotnull) FROM unnest(c.conkey) k(n) JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = k.n)
                 FROM pg_constraint c WHERE c.contype = 'f' AND c.connamespace = 'public'::regnamespace ORDER BY 2, 1""")
r = ["# Práctica 5 · Claves foráneas y acciones referenciales\n",
     "Generado desde el catálogo (`python3 tests/generar_docs_esquema.py`). Las pruebas de cada acción con datos reales están en `evidencias/02-referencial.txt` y se explican en `pruebas-referenciales.md`.\n",
     "## 2.1 y 2.2 Una fila por clave foránea\n",
     "| Restricción | Relación del modelo EER | Hija (columnas) | Padre (columnas) | ¿Admite NULL? | ON DELETE | ON UPDATE | Por qué |", "|---|---|---|---|---|---|---|---|"]
for nom, hija, padre, d, u, hc, pc, nulos in cur.fetchall():
    rel, why = FKS[nom]
    r.append(f"| `{nom}` | {rel} | {hija} ({hc}) | {padre} ({pc}) | {'sí' if nulos else 'no'} | {ACC[d]} | {ACC[u]} | {why} |")
r += ["", "Todas las claves foráneas son `NOT NULL`: en cada relación la cardinalidad mínima del lado «muchos» es 1. Todas las relaciones del modelo EER quedaron como clave foránea; la relación *Parte interviene en Asunto* y la ternaria *Abogado participa* se implementaron como tablas propias (reglas R5 y R7 de la Práctica 3).",
      "", "No se usó `SET NULL` ni `SET DEFAULT`: en este dominio no existe una relación opcional cuyo hijo deba sobrevivir sin padre, ni un valor por omisión que tenga sentido (un asunto sin juzgado o una participación sin abogado serían datos inválidos)."]
open(f"{R}/docs/referencias.md", "w", encoding="utf-8").write("\n".join(r) + "\n")
print("docs/dominios.md y docs/referencias.md escritos")

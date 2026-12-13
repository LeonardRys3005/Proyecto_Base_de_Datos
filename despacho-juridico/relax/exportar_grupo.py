#!/usr/bin/env python3
"""Práctica 6-8, ejercicio 2.1: exporta una muestra de la base al formato de grupo de RelaX.
  python3 relax/exportar_grupo.py            -> escribe relax/grupo.txt
  python3 relax/exportar_grupo.py --esquema  -> además crea el esquema rx con la misma muestra,
                                                para comprobar en SQL lo mismo que RelaX calcula.
Muestra: los asuntos 1 a 8 y 151 a 157 (civiles y familiares) y todo lo que los rodea (integridad referencial conservada).
Conexión por variables de entorno PGHOST PGPORT PGUSER PGPASSWORD PGDATABASE.
Fechas y booleanos se exportan como texto ('2026-01-05', 'si'/'no'): el ISO ordena bien como cadena."""
import datetime, decimal, os, sys
import psycopg2

A = "(SELECT id_asunto FROM asunto WHERE id_asunto <= 8 OR id_asunto BETWEEN 151 AND 157)"
TABLAS = {
 "asunto": f"SELECT id_asunto, id_juzgado, num_expediente, fecha_inicio::text AS fecha_inicio, estado, materia FROM asunto WHERE id_asunto IN {A}",
 "juzgado": f"SELECT id_juzgado, nombre AS nombre_juzgado, alcaldia FROM juzgado WHERE id_juzgado IN (SELECT id_juzgado FROM asunto WHERE id_asunto IN {A})",
 "abogado": f"SELECT cedula, nombre AS nombre_abogado, COALESCE(especialidad, 'ND') AS especialidad FROM abogado WHERE cedula IN (SELECT cedula FROM participacion WHERE id_asunto IN {A})",
 "rol": "SELECT id_rol, nombre_rol FROM rol",
 "participacion": f"SELECT id_asunto, cedula, id_rol FROM participacion WHERE id_asunto IN {A}",
 "audiencia": f"SELECT id_audiencia, id_asunto, cedula, id_rol, fecha::text AS fecha, to_char(hora, 'HH24:MI') AS hora, sala FROM audiencia WHERE id_asunto IN {A}",
 "parte": f"SELECT id_parte, tipo_persona, nombre_razon_social FROM parte WHERE id_parte IN (SELECT id_parte FROM intervencion WHERE id_asunto IN {A})",
 "intervencion": f"SELECT id_asunto, id_parte, rol_procesal, CASE WHEN es_cliente THEN 'si' ELSE 'no' END AS es_cliente FROM intervencion WHERE id_asunto IN {A}",
 "juicio_civil": f"SELECT id_asunto, tipo_accion, COALESCE(monto_reclamado, 0)::float8 AS monto_reclamado FROM juicio_civil WHERE id_asunto IN {A}",
 "juicio_familiar": f"SELECT id_asunto, tipo_tramite, CASE WHEN hay_menores THEN 'si' ELSE 'no' END AS hay_menores FROM juicio_familiar WHERE id_asunto IN {A}",
}
def literal(v):
    if isinstance(v, (int, float, decimal.Decimal)): return str(v)
    return "'" + str(v).replace("'", "''") + "'"
def tipo(v): return "number" if isinstance(v, (int, float, decimal.Decimal)) else "string"

con = psycopg2.connect("")
cur = con.cursor()
salida = ["group: Despacho juridico (muestra)",
          "description[[ Muestra de la base del despacho (asuntos 1 a 8 y 151 a 157) con integridad referencial. Generado por relax/exportar_grupo.py. ]]", ""]
if "--esquema" in sys.argv:
    cur.execute("DROP SCHEMA IF EXISTS rx CASCADE; CREATE SCHEMA rx")
for nombre, consulta in TABLAS.items():
    cur.execute(consulta)
    cols = [d[0] for d in cur.description]
    filas = cur.fetchall()
    tipos = [tipo(filas[0][i]) if filas else "string" for i in range(len(cols))]
    salida.append(f"{nombre} = {{")
    salida.append(", ".join(f"{c}:{t}" for c, t in zip(cols, tipos)))
    salida += [", ".join(literal(v) for v in f) for f in filas]
    salida += ["}", ""]
    print(f"{nombre:16s} {len(filas):3d} renglones")
    if "--esquema" in sys.argv:
        cur.execute(f"CREATE TABLE rx.{nombre} AS {consulta}")
if "--esquema" in sys.argv: con.commit()
dest = os.path.join(os.path.dirname(os.path.abspath(__file__)), "grupo.txt")
open(dest, "w", encoding="utf-8").write("\n".join(salida))
print("escrito", dest)

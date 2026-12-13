#!/usr/bin/env python3
"""Práctica 9-12, ejercicio 2.3: crea el esquema en SQLite, carga LOS MISMOS CSV, ejecuta 5 consultas
y compara cada resultado, fila por fila, con el que devuelve PostgreSQL. Escribe portabilidad/resultado-sqlite.txt.
Conexión a PostgreSQL por variables PG*."""
import csv, os, sqlite3, sys
import psycopg2
RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
D = f"{RAIZ}/db/seed/datos"
lite = sqlite3.connect(":memory:")
lite.executescript(open(f"{RAIZ}/portabilidad/esquema-sqlite.sql", encoding="utf-8").read())
BOOL = {"hay_menores", "es_cliente", "cumplido"}
ORDEN = ["juzgado", "abogado", "rol", "parte", "persona_fisica", "persona_moral", "telefono_parte", "correo_parte", "asunto",
         "juicio_civil", "juicio_familiar", "intervencion", "participacion", "actuacion", "termino", "audiencia"]
cargados = {}
for t in ORDEN:
    filas = list(csv.DictReader(open(f"{D}/{t}.csv", encoding="utf-8")))
    cols = list(filas[0].keys())
    def conv(c, v):
        if v == "": return None
        if c in BOOL: return 1 if v == "t" else 0
        return v
    lite.executemany(f"INSERT INTO {t} ({','.join(cols)}) VALUES ({','.join('?' * len(cols))})",
                     [[conv(c, r[c]) for c in cols] for r in filas])
    cargados[t] = len(filas)
lite.commit()
# total_actuaciones es dato derivado (en PostgreSQL lo mantiene un disparador): aquí se recalcula una vez
lite.execute("UPDATE asunto SET total_actuaciones = (SELECT count(*) FROM actuacion x WHERE x.id_asunto = asunto.id_asunto)")
pg = psycopg2.connect("").cursor()

# (nombre, SQL en PostgreSQL, SQL en SQLite, cambios de sintaxis)
Q = [
("10-group-by", "SELECT materia, estado, COUNT(*) FROM asunto GROUP BY materia, estado ORDER BY materia, estado",
 "SELECT materia, estado, COUNT(*) FROM asunto GROUP BY materia, estado ORDER BY materia, estado", "ninguno"),
("14-join-cinco-tablas",
 "SELECT au.fecha::text, to_char(au.hora,'HH24:MI'), j.nombre, a.num_expediente, ab.nombre, r.nombre_rol FROM audiencia au JOIN asunto a ON a.id_asunto=au.id_asunto JOIN juzgado j ON j.id_juzgado=a.id_juzgado JOIN abogado ab ON ab.cedula=au.cedula JOIN rol r ON r.id_rol=au.id_rol WHERE au.fecha BETWEEN DATE '2026-12-14' AND DATE '2026-12-18' ORDER BY 1,2,4,5",
 "SELECT au.fecha, au.hora, j.nombre, a.num_expediente, ab.nombre, r.nombre_rol FROM audiencia au JOIN asunto a ON a.id_asunto=au.id_asunto JOIN juzgado j ON j.id_juzgado=a.id_juzgado JOIN abogado ab ON ab.cedula=au.cedula JOIN rol r ON r.id_rol=au.id_rol WHERE au.fecha BETWEEN '2026-12-14' AND '2026-12-18' ORDER BY 1,2,4,5",
 "DATE '...' -> cadena ISO; DATE -> TEXT; hora como TEXT 'HH:MM'"),
("20-except",
 "SELECT id_asunto FROM asunto WHERE estado='activo' EXCEPT SELECT id_asunto FROM audiencia WHERE fecha > DATE '2026-12-11' ORDER BY 1",
 "SELECT id_asunto FROM asunto WHERE estado='activo' EXCEPT SELECT id_asunto FROM audiencia WHERE fecha > '2026-12-11' ORDER BY 1",
 "DATE '...' -> cadena ISO"),
("25-division",
 "SELECT ab.cedula FROM abogado ab WHERE NOT EXISTS (SELECT 1 FROM asunto a WHERE a.id_juzgado=(SELECT id_juzgado FROM juzgado WHERE nombre='Juzgado 12.º Civil') AND NOT EXISTS (SELECT 1 FROM participacion p WHERE p.id_asunto=a.id_asunto AND p.cedula=ab.cedula)) ORDER BY 1",
 "SELECT ab.cedula FROM abogado ab WHERE NOT EXISTS (SELECT 1 FROM asunto a WHERE a.id_juzgado=(SELECT id_juzgado FROM juzgado WHERE nombre='Juzgado 12.º Civil') AND NOT EXISTS (SELECT 1 FROM participacion p WHERE p.id_asunto=a.id_asunto AND p.cedula=ab.cedula)) ORDER BY 1",
 "ninguno"),
("28-ventana-acumulado",
 "WITH m AS (SELECT date_trunc('month', fecha_inicio)::date AS mes, COUNT(*) AS n FROM asunto WHERE fecha_inicio >= DATE '2026-01-01' GROUP BY 1) SELECT mes::text, n, SUM(n) OVER (ORDER BY mes)::int FROM m ORDER BY 1",
 "WITH m AS (SELECT date(fecha_inicio, 'start of month') AS mes, COUNT(*) AS n FROM asunto WHERE fecha_inicio >= '2026-01-01' GROUP BY 1) SELECT mes, n, SUM(n) OVER (ORDER BY mes) FROM m ORDER BY 1",
 "date_trunc('month', x) -> date(x, 'start of month'); ::date eliminado"),
]
out, fallos = ["Comparación PostgreSQL vs SQLite (mismos CSV)", "tablas cargadas: " + ", ".join(f"{t}={n}" for t, n in cargados.items()), ""], 0
for nombre, sp, sl, cambio in Q:
    pg.execute(sp); a = [tuple(str(v) for v in r) for r in pg.fetchall()]
    b = [tuple(str(v) for v in r) for r in lite.execute(sl).fetchall()]
    ok = a == b; fallos += not ok
    out.append(f"{'IGUAL ' if ok else 'DIFIERE'} {nombre}: {len(a)} filas en PostgreSQL, {len(b)} en SQLite | cambios: {cambio}")
# prueba del disparador portado y de las claves foráneas
for descripcion, sql in [("disparador: audiencia en sábado", "INSERT INTO audiencia (id_asunto,cedula,id_rol,fecha,hora,sala) SELECT id_asunto,cedula,id_rol,'2027-01-02','10:00','A' FROM participacion LIMIT 1"),
                         ("FK: actuación de un asunto inexistente", "INSERT INTO actuacion (id_asunto,no_actuacion,fecha,tipo) VALUES (999999,1,'2026-01-05','demanda')"),
                         ("CHECK: CURP mal formada", "UPDATE persona_fisica SET curp='ABC123' WHERE id_parte=1")]:
    try:
        lite.execute(sql); out.append(f"FALLA  {descripcion}: SQLite NO lo rechazó"); fallos += 1
    except sqlite3.Error as e:
        out.append(f"RECHAZA {descripcion}: {e}")
open(f"{RAIZ}/portabilidad/resultado-sqlite.txt", "w", encoding="utf-8").write("\n".join(out) + "\n")
print("\n".join(out)); sys.exit(1 if fallos else 0)

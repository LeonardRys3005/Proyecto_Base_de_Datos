#!/usr/bin/env python3
"""Recalcula en Python, desde los CSV, el resultado de varias consultas y lo
compara con lo que devuelve PostgreSQL. Si algo difiere, sale con código 1.
Uso: PG* en el entorno (PGHOST, PGUSER, PGPASSWORD, PGDATABASE)."""
import csv, datetime as dt, os, subprocess, sys
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "db", "seed", "datos")
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "consultas")
HOY = dt.date(2026, 12, 11)
def leer(n): return list(csv.DictReader(open(f"{D}/{n}.csv", encoding="utf-8")))
def d(s): return dt.date.fromisoformat(s)
def sql(f):
    out = subprocess.run(["psql", "-X", "-At", "-P", "footer=off", "-F", "|", "-f", f"{R}/{f}.sql"],
                         capture_output=True, text=True, check=True).stdout.strip()
    return [l for l in out.split("\n") if l]
asu, par, aud, ter, jc = leer("asunto"), leer("participacion"), leer("audiencia"), leer("termino"), leer("juicio_civil")
jf, inter, abo = leer("juicio_familiar"), leer("intervencion"), leer("abogado")
fallos = 0
def chk(nombre, esperado, obtenido):
    global fallos
    ok = esperado == obtenido
    fallos += not ok
    print(("OK  " if ok else "FALLA"), nombre, "" if ok else f"esperado={esperado} obtenido={obtenido}")

chk("04-between", sum(1 for a in asu if a["materia"] == "civil" and d("2025-01-01") <= d(a["fecha_inicio"]) <= d("2025-12-31")), len(sql("04-between")))
chk("05-in", sum(1 for a in asu if a["materia"] == "familiar" and a["estado"] in ("suspendido", "archivado")), len(sql("05-in")))
chk("06-is-null", sum(1 for p in leer("parte") if p["calle_numero"] == ""), len(sql("06-is-null")))
chk("08-agregadas", [str(len(jc)), str(sum(1 for r in jc if r["monto_reclamado"])), ], sql("08-agregadas")[0].split("|")[:2])
chk("10-group-by total", 260, sum(int(l.split("|")[2]) for l in sql("10-group-by")))
por_ab = {}
for p in par: por_ab.setdefault(p["cedula"], set()).add(p["id_asunto"])
chk("11-having", sum(1 for s in por_ab.values() if len(s) >= 15), len(sql("11-having")))
con_aud = {a["id_asunto"] for a in aud}
chk("15-left-join", sum(1 for a in asu if a["estado"] == "activo" and a["id_asunto"] not in con_aud), len(sql("15-left-join")))
fut = {a["id_asunto"] for a in aud if d(a["fecha"]) > HOY}
chk("20-except", sum(1 for a in asu if a["estado"] == "activo" and a["id_asunto"] not in fut), len(sql("20-except")))
mat = {a["id_asunto"]: a["materia"] for a in asu}
civ = {p["cedula"] for p in par if p["id_rol"] == "1" and mat[p["id_asunto"]] == "civil"}
fam = {p["cedula"] for p in par if p["id_rol"] == "1" and mat[p["id_asunto"]] == "familiar"}
chk("19-intersect", len(civ & fam), len(sql("19-intersect")))
prom = sum(float(r["monto_reclamado"]) for r in jc if r["monto_reclamado"]) / sum(1 for r in jc if r["monto_reclamado"])
chk("21-subconsulta-where (hasta 15)", min(15, sum(1 for r in jc if r["monto_reclamado"] and float(r["monto_reclamado"]) > prom)), len(sql("21-subconsulta-where")))
men = {r["id_asunto"] for r in jf if r["hay_menores"] == "t"}
cli = {i["id_parte"] for i in inter if i["es_cliente"] == "t" and i["id_asunto"] in men}
chk("22-subconsulta-in", len(cli), len(sql("22-subconsulta-in")))
cit = {a["cedula"] for a in aud if a["resultado"] == "Se cita para sentencia"}
chk("24-exists", len(cit), len(sql("24-exists-correlacionada")))
jp = {a["id_asunto"] for a in asu if a["id_juzgado"] == "12"}
todos = [c for c, s in por_ab.items() if jp <= s]
chk("25-division", len(todos), len(sql("25-division-no-exists")))
venc = sum(1 for t in ter if t["cumplido"] == "f" and d(t["fecha_vencimiento"]) < HOY)
urg = sum(1 for t in ter if t["cumplido"] == "f" and HOY <= d(t["fecha_vencimiento"]) <= HOY + dt.timedelta(days=7))
tiempo = sum(1 for t in ter if t["cumplido"] == "f" and d(t["fecha_vencimiento"]) > HOY + dt.timedelta(days=7))
obt = {l.split("|")[0]: int(l.split("|")[1]) for l in sql("30-case")}
chk("30-case", {"vencido": venc, "urgente": urg, "en tiempo": tiempo}, obt)
sys.exit(1 if fallos else 0)

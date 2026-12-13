#!/usr/bin/env python3
"""Práctica 4 ejercicio 1.4 (punto 6): diferencia de tiempo entre un INSERT por renglón y COPY.
Usa una tabla temporal para no tocar los datos. Variables PG* en el entorno."""
import io, time, psycopg2
N = 20000
con = psycopg2.connect("")  # toma PGHOST, PGUSER, PGPASSWORD, PGDATABASE del entorno
cur = con.cursor()
cur.execute("CREATE TEMP TABLE prueba_carga (id INT, texto VARCHAR(30))")
t = time.perf_counter()
for i in range(N):
    cur.execute("INSERT INTO prueba_carga VALUES (%s, %s)", (i, f"renglon {i}"))
t_insert = time.perf_counter() - t
cur.execute("TRUNCATE prueba_carga")
buf = io.StringIO("".join(f"{i}\trenglon {i}\n" for i in range(N)))
t = time.perf_counter()
cur.copy_from(buf, "prueba_carga", columns=("id", "texto"))
t_copy = time.perf_counter() - t
print(f"{N} renglones: INSERT uno por uno = {t_insert:.2f} s | COPY = {t_copy:.3f} s | COPY es {t_insert / t_copy:.0f}x más rápido")
con.rollback()

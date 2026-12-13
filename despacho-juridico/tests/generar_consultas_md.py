#!/usr/bin/env python3
"""Ejecuta cada consulta de consultas/*.sql y escribe consultas.md con la
pregunta, el SQL, el número de renglones y las primeras filas."""
import glob, os, subprocess
raiz = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
carpeta = os.path.join(raiz, "consultas")
salida = []
salida.append("# Parte 3.1 · Consultas SQL sobre el despacho\n")
salida.append("Todas se ejecutan con `psql -f consultas/NN-nombre.sql` sobre la base poblada. "
              "Los resultados de este archivo se regeneran con `python3 tests/generar_consultas_md.py`. "
              "La fecha de corte de los datos es el **11 de diciembre de 2026** y está escrita en las consultas "
              "(no se usa `CURRENT_DATE`) para que los resultados sean reproducibles.\n")
salida.append("Los resultados de 14 de ellas se recalculan además con Python sobre los CSV "
              "(`tests/verificar_consultas.py`) y deben coincidir.\n")
for f in sorted(glob.glob(os.path.join(carpeta, "[0-9]*.sql"))):
    texto = open(f, encoding="utf-8").read()
    enc = {k: "" for k in ("Tema", "Pregunta", "Correcta porque")}
    cuerpo = []
    for linea in texto.splitlines():
        if linea.startswith("-- ") and ":" in linea and linea[3:].split(":")[0] in enc:
            k, v = linea[3:].split(":", 1)
            enc[k] = v.strip()
        elif not linea.startswith("--"):
            cuerpo.append(linea)
    sql = "\n".join(cuerpo).strip()
    r = subprocess.run(["psql", "-X", "-A", "-F", " | ", "-f", f], capture_output=True, text=True)
    lineas = r.stdout.strip().split("\n")
    pie = lineas[-1] if lineas and lineas[-1].startswith("(") else ""
    cabecera, filas = (lineas[0] if lineas else ""), lineas[1:-1] if pie else lineas[1:]
    nombre = os.path.basename(f)[:-4]
    salida.append(f"## {nombre.split('-', 1)[0]}. {enc['Tema']}\n")
    salida.append(f"**Pregunta.** {enc['Pregunta']}\n")
    salida.append(f"```sql\n{sql}\n```\n")
    salida.append(f"**Resultado:** {pie.strip('()') if pie else 'sin filas'}.\n")
    if filas:
        salida.append("```text\n" + "\n".join([cabecera] + filas[:6] + (["..."] if len(filas) > 6 else [])) + "\n```\n")
    salida.append(f"**Por qué es correcta.** {enc['Correcta porque']}\n")
open(os.path.join(raiz, "consultas.md"), "w", encoding="utf-8").write("\n".join(salida))
print("consultas.md escrito")

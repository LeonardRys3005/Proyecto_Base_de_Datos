#!/usr/bin/env python3
"""Revisa la carpeta del equipo antes del Pull Request.
Uso:  python verificar-portafolio.py proyectos/<grupo>/<equipo>
Avisa de: marcadores sin llenar, posibles secretos, enlaces e imágenes relativos que no existen."""
import re, sys, pathlib
raiz = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ".")
problemas, avisos, faltan = [], [], []
secretos = [r"NGROK_AUTHTOKEN=\S{20,}", r"authtoken\s*[:=]\s*[A-Za-z0-9_]{30,}", r"postgres(ql)?://\S+:\S+@", r"WEB_PASSWORD=(?!cambiar_esto)\S+"]
marcador = re.compile(r"FILL_IN\w*|FULL_NAME|GITHUB_USER|\bREPO\b|TEAM_PR_URL|TEAM_NAME|\bGROUP\b|\[COMPLETAR[^\]]*\]")
for p in sorted(raiz.rglob("*.md")):
    t = p.read_text(errors="ignore")
    for m in sorted(set(marcador.findall(t))):
        avisos.append(f"{p.relative_to(raiz)}: {m[:40]}")
    for pat in secretos:
        if re.search(pat, t): problemas.append(f"POSIBLE SECRETO en {p} ({pat})")
    for m in re.finditer(r"\]\(([^)\s]+)\)", t):
        ref = m.group(1).split("#")[0].split("?")[0]
        if not ref or re.match(r"[a-z]+:|[A-Z0-9_]+$", ref) or "LeonardRys3005" in ref: continue
        if not (p.parent / ref).exists(): faltan.append(f"{p.relative_to(raiz)} -> {ref}")
for f in sorted(set(faltan)):
    (avisos if f.split(" -> ")[1].lower().endswith((".png", ".jpg")) else problemas).append(("captura pendiente: " if f.lower().endswith((".png", ".jpg")) else "enlace roto: ") + f)
for x in problemas: print("ERROR ", x)
resumen = {}
for a in avisos: resumen.setdefault("captura" if a.startswith("captura") else "marcador", []).append(a)
for k, v in resumen.items():
    print(f"\n{len(v)} {k}(s) pendiente(s):"); [print("  ", i) for i in v]
print(f"\n{len(problemas)} errores, {len(avisos)} avisos"); sys.exit(1 if problemas else 0)

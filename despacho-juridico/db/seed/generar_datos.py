#!/usr/bin/env python3
"""Genera datos SINTÉTICOS del despacho en CSV (db/seed/datos/*.csv).

Determinista: con la misma semilla produce siempre los mismos archivos.
Respeta todas las restricciones del esquema (CHECK, UNIQUE y claves foráneas).
Uso:  python3 db/seed/generar_datos.py
"""
import csv
import datetime as dt
import os
import random
import string

random.seed(2027)
SALIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "datos")
os.makedirs(SALIDA, exist_ok=True)
HOY = dt.date(2026, 12, 11)  # fecha de corte de los datos

NOMBRES = ["Ana", "Luis", "María", "José", "Carmen", "Jorge", "Laura", "Miguel", "Patricia", "Ricardo",
           "Elena", "Fernando", "Sofía", "Alejandro", "Gabriela", "Roberto", "Daniela", "Héctor", "Verónica",
           "Raúl", "Mónica", "Arturo", "Lucía", "Sergio", "Paola", "Javier", "Teresa", "Óscar", "Rosa", "Iván"]
APELLIDOS = ["García", "Hernández", "López", "Martínez", "González", "Pérez", "Rodríguez", "Sánchez",
             "Ramírez", "Cruz", "Flores", "Gómez", "Morales", "Vázquez", "Jiménez", "Reyes", "Torres",
             "Díaz", "Gutiérrez", "Ruiz", "Mendoza", "Aguilar", "Ortiz", "Castillo", "Moreno", "Romero",
             "Álvarez", "Medina", "Chávez", "Rivera", "Salazar", "Vega", "Robles", "Ortega", "León", "Salas"]
ALCALDIAS = ["Álvaro Obregón", "Azcapotzalco", "Benito Juárez", "Coyoacán", "Cuajimalpa de Morelos",
             "Cuauhtémoc", "Gustavo A. Madero", "Iztacalco", "Iztapalapa", "La Magdalena Contreras",
             "Miguel Hidalgo", "Milpa Alta", "Tláhuac", "Tlalpan", "Venustiano Carranza", "Xochimilco"]
COLONIAS = [("Roma Norte", "06700"), ("Condesa", "06140"), ("Juárez", "06600"), ("Del Valle Centro", "03100"),
            ("Narvarte Poniente", "03020"), ("Polanco", "11560"), ("Coyoacán Centro", "04000"),
            ("Doctores", "06720"), ("Centro", "06000"), ("Anáhuac", "11320"), ("Lindavista", "07300"),
            ("Tlalpan Centro", "14000"), ("Santa María la Ribera", "06400"), ("San Ángel", "01000")]
CALLES = ["Calle Sur", "Av. Insurgentes", "Calle Durango", "Av. Reforma", "Calle Puebla", "Eje Central",
          "Calle Oaxaca", "Av. Universidad", "Calle Chihuahua", "Av. Cuauhtémoc"]
ESPECIALIDADES = ["Derecho civil", "Derecho familiar", "Derecho mercantil", "Derecho procesal", None]
ROLES = ["Responsable", "Apoyo", "Pasante", "Consultor"]
ACCIONES_CIVIL = ["Rescisión de contrato de arrendamiento", "Pago de pesos", "Usucapión",
                  "Otorgamiento y firma de escritura", "Desahucio", "Nulidad de contrato",
                  "Reivindicatoria", "Cumplimiento de contrato"]
TRAMITES_FAM = ["Divorcio incausado", "Pensión alimenticia", "Guarda y custodia", "Convivencia",
                "Adopción", "Rectificación de acta", "Juicio sucesorio", "Reconocimiento de paternidad"]
CON_MENORES = {"Pensión alimenticia", "Guarda y custodia", "Convivencia", "Adopción",
               "Reconocimiento de paternidad"}
TIPOS_ACT = ["contestacion", "acuerdo", "promocion", "notificacion", "audiencia", "sentencia", "recurso"]
RAZ_A = ["Inmobiliaria", "Comercializadora", "Constructora", "Distribuidora", "Servicios", "Grupo",
         "Transportes", "Alimentos", "Consultoría", "Textiles"]
RAZ_B = ["del Valle", "Reforma", "Chapultepec", "Anáhuac", "Polanco", "Aztlán", "Tenochtitlan",
         "Mexicana", "Metropolitana", "del Centro", "Cuauhtémoc", "Insurgentes"]
RAZ_C = ["S.A. de C.V.", "S.C.", "S.A.P.I. de C.V.", "S. de R.L."]
RESULTADOS = ["Se desahogó la audiencia", "Se difiere por falta de notificación",
              "Se admiten pruebas", "Se concede término para alegatos", "Se cita para sentencia"]

filas = {}


def tabla(nombre, encabezado, renglones):
    filas[nombre] = renglones
    with open(os.path.join(SALIDA, f"{nombre}.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f)
        w.writerow(encabezado)
        for r in renglones:
            w.writerow(["" if v is None else ("t" if v is True else "f" if v is False else v) for v in r])


def fecha_azar(a, b):
    return a + dt.timedelta(days=random.randint(0, (b - a).days))


def dia_habil(d):
    while d.weekday() >= 5:
        d += dt.timedelta(days=1)
    return d


# ---------------------------------------------------------------- juzgados
juzgados = []
for i in range(1, 13):
    juzgados.append((i, f"Juzgado {i}.º Civil", ALCALDIAS[(i * 3) % 16], f"{random.choice(CALLES)} {random.randint(10, 990)}"))
for i in range(1, 13):
    juzgados.append((12 + i, f"Juzgado {i}.º Familiar", ALCALDIAS[(i * 5 + 1) % 16], f"{random.choice(CALLES)} {random.randint(10, 990)}"))
tabla("juzgado", ["id_juzgado", "nombre", "alcaldia", "domicilio"], juzgados)
CIVILES = [j[0] for j in juzgados[:12]]
FAMILIARES = [j[0] for j in juzgados[12:]]
J_PEQUENO = CIVILES[-1]  # Juzgado 12.º Civil: pocos asuntos, sirve a la consulta de división

# ---------------------------------------------------------------- abogados
cedulas = set()
abogados = []
for i in range(40):
    while True:
        c = str(random.randint(1000000, 9999999))
        if c not in cedulas:
            cedulas.add(c)
            break
    nombre = f"{random.choice(NOMBRES)} {random.choice(APELLIDOS)} {random.choice(APELLIDOS)}"
    abogados.append((c, nombre, ESPECIALIDADES[i % 5]))
tabla("abogado", ["cedula", "nombre", "especialidad"], abogados)
CED = [a[0] for a in abogados]
tabla("rol", ["id_rol", "nombre_rol"], [(i + 1, r) for i, r in enumerate(ROLES)])

# ------------------------------------------------------------------- partes
partes, pf, pm, tels, correos = [], [], [], [], []
curps, rfcs = set(), set()
for pid in range(1, 401):
    domicilio = (None, None, None) if random.random() < 0.10 else (
        f"{random.choice(CALLES)} {random.randint(1, 400)}", *random.choice(COLONIAS))
    if pid <= 300:
        nombre = f"{random.choice(NOMBRES)} {random.choice(APELLIDOS)} {random.choice(APELLIDOS)}"
        partes.append((pid, "fisica", nombre, *domicilio))
        while True:
            ini = "".join(random.choice(string.ascii_uppercase) for _ in range(4))
            nac = fecha_azar(dt.date(1950, 1, 1), dt.date(2002, 12, 31))
            curp = (ini + nac.strftime("%y%m%d") + random.choice("HM") +
                    "".join(random.choice(string.ascii_uppercase) for _ in range(5)) +
                    random.choice(string.ascii_uppercase + string.digits) + str(random.randint(0, 9)))
            if curp not in curps:
                curps.add(curp)
                break
        pf.append((pid, "fisica", curp, nac))
    else:
        nombre = f"{random.choice(RAZ_A)} {random.choice(RAZ_B)} {pid} {random.choice(RAZ_C)}"
        partes.append((pid, "moral", nombre, *domicilio))
        while True:
            rfc = ("".join(random.choice(string.ascii_uppercase) for _ in range(3)) +
                   fecha_azar(dt.date(1985, 1, 1), dt.date(2020, 12, 31)).strftime("%y%m%d") +
                   "".join(random.choice(string.ascii_uppercase + string.digits) for _ in range(3)))
            if rfc not in rfcs:
                rfcs.add(rfc)
                break
        pm.append((pid, "moral", rfc, f"{random.choice(NOMBRES)} {random.choice(APELLIDOS)} {random.choice(APELLIDOS)}"))
    for _ in range(random.choice([0, 1, 1, 2])):
        t = "55" + "".join(random.choice(string.digits) for _ in range(8))
        if (pid, t) not in [(x[0], x[1]) for x in tels[-3:]]:
            tels.append((pid, t))
    if pid > 300 or random.random() < 0.7:
        correos.append((pid, f"contacto{pid}@correo-ejemplo.mx"))
tabla("parte", ["id_parte", "tipo_persona", "nombre_razon_social", "calle_numero", "colonia", "codigo_postal"], partes)
tabla("persona_fisica", ["id_parte", "tipo_persona", "curp", "fecha_nacimiento"], pf)
tabla("persona_moral", ["id_parte", "tipo_persona", "rfc", "representante_legal"], pm)
tabla("telefono_parte", ["id_parte", "telefono"], sorted(set(tels)))
tabla("correo_parte", ["id_parte", "correo"], correos)
FIS = [p[0] for p in partes if p[1] == "fisica"]
TODAS = [p[0] for p in partes]

# ------------------------------------------------------------------ asuntos
asuntos, civ, fam, inter, partic = [], [], [], [], []
usados = set()
N_ASUNTOS = 260
for aid in range(1, N_ASUNTOS + 1):
    materia = "civil" if aid <= 150 else "familiar"
    if aid <= 5:                       # los 5 asuntos del juzgado pequeño
        j = J_PEQUENO
    elif materia == "civil":
        j = random.choice(CIVILES[:-1])
    else:
        j = random.choice(FAMILIARES)
    inicio = fecha_azar(dt.date(2023, 1, 2), dt.date(2026, 11, 20))
    while True:
        exp = f"{random.randint(1, 999)}/{inicio.year}"
        if (j, exp) not in usados:
            usados.add((j, exp))
            break
    estado = random.choices(["activo", "suspendido", "concluido", "archivado"], [55, 10, 25, 10])[0]
    asuntos.append((aid, j, exp, inicio, estado, materia))
    if materia == "civil":
        monto = None if random.random() < 0.10 else round(random.lognormvariate(12.2, 1.0), 2)
        civ.append((aid, "civil", random.choice(ACCIONES_CIVIL), monto))
    else:
        tr = random.choice(TRAMITES_FAM)
        menores = True if tr in CON_MENORES else random.random() < 0.15
        fam.append((aid, "familiar", tr, menores))
    # partes: actor, demandado y a veces un tercero; un solo cliente
    pool = FIS if materia == "familiar" else TODAS
    elegidas = random.sample(pool, 3 if random.random() < 0.15 else 2)
    roles_proc = ["actor", "demandado", "tercero"][:len(elegidas)]
    cliente = 0 if random.random() < 0.65 else 1
    for k, (pid, rp) in enumerate(zip(elegidas, roles_proc)):
        inter.append((aid, pid, rp, k == cliente))
    # abogados: responsable + apoyo/pasante/consultor distintos
    if aid <= 5:
        equipo = [CED[0]] + ([CED[1]] if aid <= 4 else [])   # CED[0] en los 5, CED[1] en 4 de 5
        equipo += random.sample(CED[2:], 1)
    else:
        equipo = random.sample(CED, random.choice([1, 2, 2, 3]))
    for k, ced in enumerate(equipo):
        rol = 1 if k == 0 else random.choice([2, 2, 3, 4])
        partic.append((aid, ced, rol))
tabla("asunto", ["id_asunto", "id_juzgado", "num_expediente", "fecha_inicio", "estado", "materia"], asuntos)
tabla("juicio_civil", ["id_asunto", "materia", "tipo_accion", "monto_reclamado"], civ)
tabla("juicio_familiar", ["id_asunto", "materia", "tipo_tramite", "hay_menores"], fam)
tabla("intervencion", ["id_asunto", "id_parte", "rol_procesal", "es_cliente"], inter)
tabla("participacion", ["id_asunto", "cedula", "id_rol"], partic)

# --------------------------------------------------- actuaciones y términos
actu, term = [], []
for aid, j, exp, inicio, estado, materia in asuntos:
    n = random.randint(3, 9)
    tope = min(HOY, inicio + dt.timedelta(days=500))
    fechas = sorted(fecha_azar(inicio, tope) for _ in range(n))
    for no, f in enumerate(fechas, start=1):
        tipo = "demanda" if no == 1 else random.choice(TIPOS_ACT)
        desc = None if random.random() < 0.2 else f"{tipo.capitalize()} en el expediente {exp}"
        actu.append((aid, no, f, tipo, desc))
        if random.random() < 0.45:
            for nt in range(1, 3 if random.random() < 0.10 else 2):
                venc = f + dt.timedelta(days=random.randint(3, 30))
                cumplido = venc < HOY and random.random() < 0.85
                term.append((aid, no, nt, venc, cumplido))
tabla("actuacion", ["id_asunto", "no_actuacion", "fecha", "tipo", "descripcion"], actu)
tabla("termino", ["id_asunto", "no_actuacion", "no_termino", "fecha_vencimiento", "cumplido"], term)

# --------------------------------------------------------------- audiencias
aud, ocupado = [], set()
por_asunto = {}
for aid, ced, rol in partic:
    por_asunto.setdefault(aid, []).append((ced, rol))
aid_aud = 1
for aid, j, exp, inicio, estado, materia in asuntos:
    for _ in range(random.choice([0, 1, 1, 2, 2, 3])):
        ced, rol = random.choice(por_asunto[aid])
        for _intento in range(20):
            f = dia_habil(fecha_azar(inicio + dt.timedelta(days=10), dt.date(2027, 3, 31)))
            hora = dt.time(random.randint(9, 16), random.choice([0, 30]))
            if (ced, f, hora) not in ocupado:
                ocupado.add((ced, f, hora))
                res = random.choice(RESULTADOS) if f < HOY else None
                aud.append((aid_aud, aid, ced, rol, f, hora.strftime("%H:%M"), f"Sala {random.choice('ABCDEF')}", res))
                aid_aud += 1
                break
tabla("audiencia", ["id_audiencia", "id_asunto", "cedula", "id_rol", "fecha", "hora", "sala", "resultado"], aud)

for nombre, r in filas.items():
    print(f"{nombre:16s} {len(r):5d} renglones")

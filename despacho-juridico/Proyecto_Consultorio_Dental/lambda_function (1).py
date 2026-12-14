import base64
import json
import ssl
import traceback
from datetime import date, datetime, time, timedelta, timezone
from decimal import Decimal

import pg8000.dbapi as pg

# ============================================================
#  CONFIGURACIÓN
# ============================================================
DB_HOST = "TU-INSTANCIA.xxxxxxxx.mx-central-1.rds.amazonaws.com"
DB_PORT = 5432
DB_NAME = "consultorio"
DB_USER = "postgres"
DB_PASSWORD = "CAMBIA_ESTA_CONTRASEÑA"
DB_SSL = "require"                      # require
DB_CA_FILE = "rds-global-bundle.pem"    
PREFIJO = "/server_function"            
APP_TZ = "America/Mexico_City"      
CORS_ORIGIN = "*"                       # "https://TU-USUARIO.github.io"
# ============================================================

ESTADOS = ("programada", "confirmada", "completada", "cancelada", "no_asistio")
ESTADOS_INACTIVOS = ("cancelada", "no_asistio")
PIEZAS_OHIS = (16, 11, 26, 36, 31, 46)


# ============================================================
#  Utilidades generales
# ============================================================
class ApiError(Exception):
    def __init__(self, status, msg):
        super().__init__(msg)
        self.status = status
        self.msg = msg


def _serializar(o):
    if isinstance(o, datetime):
        return o.strftime("%Y-%m-%dT%H:%M") if o.second == 0 else o.isoformat()
    if isinstance(o, date):
        return o.isoformat()
    if isinstance(o, time):
        return o.strftime("%H:%M")
    if isinstance(o, Decimal):
        return float(o)
    raise TypeError(f"No serializable: {type(o)}")


def _resp(status, data, texto=False):
    headers = {
        "Access-Control-Allow-Origin": CORS_ORIGIN,
        "Access-Control-Allow-Methods": "GET,POST,PUT,PATCH,DELETE,OPTIONS",
        "Access-Control-Allow-Headers": "Content-Type",
        "Content-Type": "text/plain; charset=utf-8" if texto else "application/json; charset=utf-8",
    }
    if status == 204:
        return {"statusCode": 204, "headers": headers, "body": ""}
    cuerpo = data if texto else json.dumps(data, default=_serializar, ensure_ascii=False)
    return {"statusCode": status, "headers": headers, "body": cuerpo}


def _hoy():
    try:
        from zoneinfo import ZoneInfo
        return datetime.now(ZoneInfo(APP_TZ)).date()
    except Exception:
        return datetime.now(timezone(timedelta(hours=-6))).date()


# ---------- validaciones ----------
def _int(v, campo, minimo=1, maximo=None, requerido=True):
    if v is None or v == "":
        if requerido:
            raise ApiError(400, f"Falta el campo '{campo}'")
        return None
    if isinstance(v, bool):
        raise ApiError(400, f"'{campo}' debe ser un entero")
    try:
        n = int(str(v).strip())
    except ValueError:
        raise ApiError(400, f"'{campo}' debe ser un entero")
    if n < minimo or (maximo is not None and n > maximo):
        rango = f">= {minimo}" if maximo is None else f"entre {minimo} y {maximo}"
        raise ApiError(400, f"'{campo}' debe ser {rango}")
    return n


def _texto(v, campo, maximo, requerido=True):
    if v is None or (isinstance(v, str) and not v.strip()):
        if requerido:
            raise ApiError(400, f"Falta el campo '{campo}'")
        return None
    if not isinstance(v, str):
        raise ApiError(400, f"'{campo}' debe ser texto")
    v = v.strip()
    if len(v) > maximo:
        raise ApiError(400, f"'{campo}' excede {maximo} caracteres")
    return v


def _parse(v, campo, formatos, ejemplo, requerido=True):
    if v is None or v == "":
        if requerido:
            raise ApiError(400, f"Falta el campo '{campo}'")
        return None
    for f in formatos:
        try:
            return datetime.strptime(str(v).strip(), f)
        except ValueError:
            continue
    raise ApiError(400, f"'{campo}' tiene formato inválido (usa {ejemplo})")


def _fecha(v, campo, requerido=True):
    d = _parse(v, campo, ("%Y-%m-%d",), "AAAA-MM-DD", requerido)
    return d.date() if d else None


def _fechahora(v, campo, requerido=True):
    return _parse(v, campo, ("%Y-%m-%dT%H:%M", "%Y-%m-%dT%H:%M:%S", "%Y-%m-%d %H:%M"),
                  "AAAA-MM-DDTHH:MM", requerido)


def _hora(v, campo):
    return _parse(v, campo, ("%H:%M", "%H:%M:%S"), "HH:MM").time()


# ============================================================
#  Conexión a PostgreSQL (se reutiliza entre invocaciones)
# ============================================================
_conn = None


def _conectar():
    global _conn
    if _conn is None:
        modo = DB_SSL.lower()
        ctx = None
        if modo != "disable":
            ctx = ssl.create_default_context()
            if modo == "verify":
                ctx.load_verify_locations(DB_CA_FILE)
            else:
                ctx.check_hostname = False
                ctx.verify_mode = ssl.CERT_NONE
        _conn = pg.connect(
            host=DB_HOST,
            port=DB_PORT,
            database=DB_NAME,
            user=DB_USER,
            password=DB_PASSWORD,
            ssl_context=ctx,
            timeout=10,
        )
    return _conn


def _reset():
    global _conn
    try:
        if _conn is not None:
            _conn.close()
    except Exception:
        pass
    _conn = None


def _filas(cur, sql, params=()):
    cur.execute(sql, params)
    if cur.description is None:
        return []
    cols = [d[0] if isinstance(d[0], str) else d[0].decode() for d in cur.description]
    return [dict(zip(cols, r)) for r in cur.fetchall()]


def _una(cur, sql, params=()):
    f = _filas(cur, sql, params)
    return f[0] if f else None


def _codigo_pg(e):
    a = e.args[0] if e.args else None
    if isinstance(a, dict):
        return a.get("C"), a.get("M")
    return None, str(e)


# ============================================================
#  Comprobaciones comunes
# ============================================================
def _odontologo(cur, src):
    od = _int(src.get("id_odontologo"), "id_odontologo")
    if not _una(cur, "SELECT 1 AS x FROM odontologos WHERE id_odontologo = %s", (od,)):
        raise ApiError(404, "Odontólogo no encontrado")
    return od


def _atendido(cur, od, pac):
    """El paciente debe tener al menos una consulta con este odontólogo."""
    if not _una(cur, "SELECT 1 AS x FROM consultas WHERE id_odontologo = %s AND id_paciente = %s LIMIT 1", (od, pac)):
        raise ApiError(404, "Paciente no encontrado para este odontólogo")


# ============================================================
#  PACIENTES
# ============================================================
def pacientes_listar(cur, q, b):
    od = _odontologo(cur, q)
    return 200, _filas(cur, """
        SELECT DISTINCT p.id_paciente, p.nombre_completo
        FROM pacientes p JOIN consultas c ON c.id_paciente = p.id_paciente
        WHERE c.id_odontologo = %s
        ORDER BY p.nombre_completo""", (od,))


def pacientes_detalle(cur, q, b):
    od = _odontologo(cur, q)
    idp = q.get("id_paciente")
    nombre = q.get("nombre")
    if idp and nombre:
        raise ApiError(400, "Envía id_paciente o nombre, no ambos")
    if not idp and not nombre:
        raise ApiError(400, "Falta id_paciente o nombre")
    sql = """SELECT p.id_paciente, p.numero_expediente, p.nombre_completo, p.fecha_nacimiento
             FROM pacientes p
             WHERE EXISTS (SELECT 1 FROM consultas c WHERE c.id_paciente = p.id_paciente AND c.id_odontologo = %s)"""
    params = [od]
    if idp:
        sql += " AND p.id_paciente = %s"
        params.append(_int(idp, "id_paciente"))
    else:
        patron = "%" + nombre.strip().replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%"
        sql += " AND p.nombre_completo ILIKE %s"
        params.append(patron)
    sql += " ORDER BY p.nombre_completo LIMIT 50"
    res = []
    for p in _filas(cur, sql, params):
        res.append({
            "paciente": p,
            "antecedentes": _filas(cur, """SELECT descripcion, fecha_diagnostico FROM antecedentes_patologicos
                                           WHERE id_paciente = %s ORDER BY fecha_diagnostico NULLS LAST""", (p["id_paciente"],)),
            "consultas": _filas(cur, """SELECT fecha_consulta, motivo_consulta FROM consultas
                                        WHERE id_paciente = %s AND id_odontologo = %s
                                        ORDER BY fecha_consulta DESC, id_consulta DESC""", (p["id_paciente"], od)),
        })
    return 200, res


def pacientes_crear(cur, q, b):
    od = _odontologo(cur, b)
    exp = _texto(b.get("numero_expediente"), "numero_expediente", 30)
    nombre = _texto(b.get("nombre_completo"), "nombre_completo", 150)
    nac = _fecha(b.get("fecha_nacimiento"), "fecha_nacimiento")
    motivo = _texto(b.get("motivo_consulta"), "motivo_consulta", 255)
    ant = b.get("antecedente")
    desc = fdx = None
    if isinstance(ant, dict):
        desc = _texto(ant.get("descripcion"), "antecedente.descripcion", 255, requerido=False)
        fdx = _fecha(ant.get("fecha_diagnostico"), "antecedente.fecha_diagnostico", requerido=False)
    elif ant is not None:
        raise ApiError(400, "'antecedente' debe ser un objeto")

    if _una(cur, "SELECT 1 AS x FROM pacientes WHERE numero_expediente = %s", (exp,)):
        raise ApiError(409, "Ya existe un paciente con ese número de expediente")
    idp = _una(cur, """INSERT INTO pacientes (numero_expediente, nombre_completo, fecha_nacimiento)
                       VALUES (%s, %s, %s) RETURNING id_paciente""", (exp, nombre, nac))["id_paciente"]
    cur.execute("INSERT INTO consultas (id_paciente, id_odontologo, fecha_consulta, motivo_consulta) VALUES (%s, %s, %s, %s)",
                (idp, od, _hoy(), motivo))
    if desc:
        cur.execute("INSERT INTO antecedentes_patologicos (id_paciente, descripcion, fecha_diagnostico) VALUES (%s, %s, %s)",
                    (idp, desc, fdx))
    return 201, idp


def pacientes_actualizar(cur, q, b):
    od = _odontologo(cur, b)
    idp = _int(b.get("id_paciente"), "id_paciente")
    nombre = _texto(b.get("nombre_completo"), "nombre_completo", 150)
    nac = _fecha(b.get("fecha_nacimiento"), "fecha_nacimiento")
    _atendido(cur, od, idp)
    cur.execute("UPDATE pacientes SET nombre_completo = %s, fecha_nacimiento = %s WHERE id_paciente = %s", (nombre, nac, idp))
    return 200, "Paciente actualizado"


def pacientes_eliminar(cur, q, b):
    od = _odontologo(cur, q)
    idp = _int(q.get("id_paciente"), "id_paciente")
    _atendido(cur, od, idp)
    cur.execute("DELETE FROM indices_higiene WHERE id_odontologo = %s AND id_paciente = %s", (od, idp))
    cur.execute("DELETE FROM citas WHERE id_odontologo = %s AND id_paciente = %s", (od, idp))
    cur.execute("DELETE FROM consultas WHERE id_odontologo = %s AND id_paciente = %s", (od, idp))
    quedan = _una(cur, """SELECT (EXISTS (SELECT 1 FROM consultas WHERE id_paciente = %s)
                                OR EXISTS (SELECT 1 FROM citas WHERE id_paciente = %s)
                                OR EXISTS (SELECT 1 FROM indices_higiene WHERE id_paciente = %s)) AS q""",
                  (idp, idp, idp))["q"]
    if quedan:
        return 200, "Se eliminaron tus registros del paciente; sigue siendo atendido por otro odontólogo"
    cur.execute("DELETE FROM pacientes WHERE id_paciente = %s", (idp,))
    return 200, "Paciente eliminado por completo"


# ============================================================
#  CITAS
# ============================================================
def _validar_agenda(cur, od, ini, fin, forzar, excluir=None):
    if not forzar:
        if fin.date() != ini.date():
            raise ApiError(400, "La cita debe iniciar y terminar el mismo día")
        hs = _filas(cur, "SELECT dia_semana, hora_inicio, hora_fin FROM horarios_odontologo WHERE id_odontologo = %s", (od,))
        # Sin horarios configurados = sin restricción de horario
        if hs and not any(h["dia_semana"] == ini.isoweekday() and h["hora_inicio"] <= ini.time() and fin.time() <= h["hora_fin"]
                          for h in hs):
            raise ApiError(409, "La cita queda fuera del horario del odontólogo (usa 'forzar' para ignorarlo)")
        if _una(cur, """SELECT 1 AS x FROM bloqueos_agenda
                        WHERE id_odontologo = %s AND fecha_inicio < %s AND fecha_fin > %s LIMIT 1""", (od, fin, ini)):
            raise ApiError(409, "La cita traslapa con un bloqueo de agenda (usa 'forzar' para ignorarlo)")
    sql = """SELECT 1 AS x FROM citas
             WHERE id_odontologo = %s AND estado NOT IN ('cancelada', 'no_asistio')
               AND fecha_inicio < %s AND fecha_inicio + make_interval(mins => duracion_min) > %s"""
    params = [od, fin, ini]
    if excluir is not None:
        sql += " AND id_cita <> %s"
        params.append(excluir)
    if _una(cur, sql + " LIMIT 1", params):
        raise ApiError(409, "La cita traslapa con otra cita")


def citas_listar(cur, q, b):
    od = _odontologo(cur, q)
    sql = """SELECT c.id_cita, c.id_paciente, p.nombre_completo, c.fecha_inicio, c.duracion_min,
                    c.motivo, c.notas, c.estado
             FROM citas c JOIN pacientes p ON p.id_paciente = c.id_paciente
             WHERE c.id_odontologo = %s"""
    params = [od]
    desde = _fecha(q.get("desde"), "desde", requerido=False)
    hasta = _fecha(q.get("hasta"), "hasta", requerido=False)
    if desde:
        sql += " AND c.fecha_inicio >= %s"
        params.append(datetime.combine(desde, time.min))
    if hasta:
        sql += " AND c.fecha_inicio < %s"
        params.append(datetime.combine(hasta + timedelta(days=1), time.min))
    if q.get("estado"):
        if q["estado"] not in ESTADOS:
            raise ApiError(400, "estado inválido. Valores: " + ", ".join(ESTADOS))
        sql += " AND c.estado = %s"
        params.append(q["estado"])
    if q.get("id_paciente"):
        sql += " AND c.id_paciente = %s"
        params.append(_int(q["id_paciente"], "id_paciente"))
    return 200, _filas(cur, sql + " ORDER BY c.fecha_inicio LIMIT 1000", params)


def citas_crear(cur, q, b):
    od = _odontologo(cur, b)
    idp = _int(b.get("id_paciente"), "id_paciente")
    ini = _fechahora(b.get("fecha_inicio"), "fecha_inicio")
    dur = _int(b.get("duracion_min"), "duracion_min", 5, 720)
    motivo = _texto(b.get("motivo"), "motivo", 255)
    notas = _texto(b.get("notas"), "notas", 1000, requerido=False)
    _atendido(cur, od, idp)
    _validar_agenda(cur, od, ini, ini + timedelta(minutes=dur), bool(b.get("forzar")))
    r = _una(cur, """INSERT INTO citas (id_odontologo, id_paciente, fecha_inicio, duracion_min, motivo, notas, estado)
                     VALUES (%s, %s, %s, %s, %s, %s, 'programada') RETURNING id_cita""",
             (od, idp, ini, dur, motivo, notas))
    return 201, r["id_cita"]


def citas_actualizar(cur, q, b):
    od = _odontologo(cur, b)
    idc = _int(b.get("id_cita"), "id_cita")
    actual = _una(cur, "SELECT * FROM citas WHERE id_cita = %s AND id_odontologo = %s", (idc, od))
    if not actual:
        raise ApiError(404, "Cita no encontrada")
    ini = _fechahora(b.get("fecha_inicio"), "fecha_inicio", requerido=False) or actual["fecha_inicio"]
    dur = _int(b.get("duracion_min"), "duracion_min", 5, 720, requerido=False) or actual["duracion_min"]
    motivo = _texto(b.get("motivo"), "motivo", 255, requerido=False) or actual["motivo"]
    notas = _texto(b.get("notas"), "notas", 1000, requerido=False) if "notas" in b else actual["notas"]
    if actual["estado"] not in ESTADOS_INACTIVOS:
        _validar_agenda(cur, od, ini, ini + timedelta(minutes=dur), bool(b.get("forzar")), excluir=idc)
    cur.execute("""UPDATE citas SET fecha_inicio = %s, duracion_min = %s, motivo = %s, notas = %s
                   WHERE id_cita = %s AND id_odontologo = %s""", (ini, dur, motivo, notas, idc, od))
    return 200, "Cita actualizada"


def citas_estado(cur, q, b):
    od = _odontologo(cur, b)
    idc = _int(b.get("id_cita"), "id_cita")
    estado = b.get("estado")
    if estado not in ESTADOS:
        raise ApiError(400, "estado inválido. Valores: " + ", ".join(ESTADOS))
    actual = _una(cur, "SELECT * FROM citas WHERE id_cita = %s AND id_odontologo = %s", (idc, od))
    if not actual:
        raise ApiError(404, "Cita no encontrada")
    # Reactivar una cita cancelada no debe crear traslapes
    if actual["estado"] in ESTADOS_INACTIVOS and estado not in ESTADOS_INACTIVOS:
        fin = actual["fecha_inicio"] + timedelta(minutes=actual["duracion_min"])
        _validar_agenda(cur, od, actual["fecha_inicio"], fin, True, excluir=idc)
    cur.execute("UPDATE citas SET estado = %s WHERE id_cita = %s AND id_odontologo = %s", (estado, idc, od))
    return 200, f"Estado actualizado a '{estado}'"


def citas_eliminar(cur, q, b):
    od = _odontologo(cur, q)
    idc = _int(q.get("id_cita"), "id_cita")
    cur.execute("DELETE FROM citas WHERE id_cita = %s AND id_odontologo = %s", (idc, od))
    if cur.rowcount == 0:
        raise ApiError(404, "Cita no encontrada")
    return 200, "Cita eliminada"


# ============================================================
#  AGENDA
# ============================================================
def agenda_consultar(cur, q, b):
    od = _odontologo(cur, q)
    desde = _fecha(q.get("desde"), "desde")
    hasta = _fecha(q.get("hasta"), "hasta")
    if hasta < desde:
        raise ApiError(400, "'hasta' no puede ser anterior a 'desde'")
    if (hasta - desde).days > 62:
        raise ApiError(400, "El rango máximo es de 62 días")
    ini = datetime.combine(desde, time.min)
    fin = datetime.combine(hasta + timedelta(days=1), time.min)
    return 200, {
        "citas": _filas(cur, """SELECT c.id_cita, c.fecha_inicio, c.duracion_min, c.id_paciente, p.nombre_completo,
                                       c.motivo, c.estado
                                FROM citas c JOIN pacientes p ON p.id_paciente = c.id_paciente
                                WHERE c.id_odontologo = %s AND c.fecha_inicio >= %s AND c.fecha_inicio < %s
                                ORDER BY c.fecha_inicio""", (od, ini, fin)),
        "bloqueos": _filas(cur, """SELECT id_bloqueo, fecha_inicio, fecha_fin, motivo FROM bloqueos_agenda
                                   WHERE id_odontologo = %s AND fecha_inicio < %s AND fecha_fin > %s
                                   ORDER BY fecha_inicio""", (od, fin, ini)),
        "horarios": _filas(cur, """SELECT dia_semana, hora_inicio, hora_fin FROM horarios_odontologo
                                   WHERE id_odontologo = %s ORDER BY dia_semana, hora_inicio""", (od,)),
    }


def agenda_disponibilidad(cur, q, b):
    od = _odontologo(cur, q)
    dia = _fecha(q.get("fecha"), "fecha")
    dur = _int(q.get("duracion_min") or 30, "duracion_min", 5, 720)
    paso = _int(q.get("paso") or dur, "paso", 5, 720)
    ini = datetime.combine(dia, time.min)
    fin = ini + timedelta(days=1)
    horas = _filas(cur, """SELECT hora_inicio, hora_fin FROM horarios_odontologo
                           WHERE id_odontologo = %s AND dia_semana = %s ORDER BY hora_inicio""", (od, dia.isoweekday()))
    ocupado = [(r["fecha_inicio"], r["fecha_inicio"] + timedelta(minutes=r["duracion_min"])) for r in _filas(
        cur, """SELECT fecha_inicio, duracion_min FROM citas
                WHERE id_odontologo = %s AND estado NOT IN ('cancelada', 'no_asistio')
                  AND fecha_inicio >= %s AND fecha_inicio < %s""", (od, ini, fin))]
    ocupado += [(r["fecha_inicio"], r["fecha_fin"]) for r in _filas(
        cur, """SELECT fecha_inicio, fecha_fin FROM bloqueos_agenda
                WHERE id_odontologo = %s AND fecha_inicio < %s AND fecha_fin > %s""", (od, fin, ini))]
    libres = []
    for h in horas:
        t = datetime.combine(dia, h["hora_inicio"])
        limite = datetime.combine(dia, h["hora_fin"])
        while t + timedelta(minutes=dur) <= limite:
            e = t + timedelta(minutes=dur)
            if not any(t < oe and e > os_ for os_, oe in ocupado):
                libres.append(t.strftime("%H:%M"))
            t += timedelta(minutes=paso)
    return 200, {"fecha": dia, "duracion_min": dur, "paso": paso, "disponibles": libres}


def horarios_reemplazar(cur, q, b):
    od = _odontologo(cur, b)
    lista = b.get("horarios")
    if not isinstance(lista, list):
        raise ApiError(400, "'horarios' debe ser una lista (puede ir vacía)")
    nuevos = []
    for i, h in enumerate(lista, 1):
        if not isinstance(h, dict):
            raise ApiError(400, f"Horario #{i} inválido")
        d = _int(h.get("dia_semana"), f"horarios[{i}].dia_semana", 1, 7)
        a = _hora(h.get("hora_inicio"), f"horarios[{i}].hora_inicio")
        z = _hora(h.get("hora_fin"), f"horarios[{i}].hora_fin")
        if a >= z:
            raise ApiError(400, f"Horario #{i}: hora_inicio debe ser menor que hora_fin")
        nuevos.append((d, a, z))
    nuevos.sort()
    for x, y in zip(nuevos, nuevos[1:]):
        if x[0] == y[0] and y[1] < x[2]:
            raise ApiError(400, f"Horarios traslapados el día {x[0]}")
    cur.execute("DELETE FROM horarios_odontologo WHERE id_odontologo = %s", (od,))
    for d, a, z in nuevos:
        cur.execute("INSERT INTO horarios_odontologo (id_odontologo, dia_semana, hora_inicio, hora_fin) VALUES (%s, %s, %s, %s)",
                    (od, d, a, z))
    return 200, f"Horarios actualizados ({len(nuevos)})"


def bloqueos_crear(cur, q, b):
    od = _odontologo(cur, b)
    ini = _fechahora(b.get("fecha_inicio"), "fecha_inicio")
    fin = _fechahora(b.get("fecha_fin"), "fecha_fin")
    if fin <= ini:
        raise ApiError(400, "'fecha_fin' debe ser posterior a 'fecha_inicio'")
    motivo = _texto(b.get("motivo"), "motivo", 255, requerido=False)
    r = _una(cur, "INSERT INTO bloqueos_agenda (id_odontologo, fecha_inicio, fecha_fin, motivo) VALUES (%s, %s, %s, %s) RETURNING id_bloqueo",
             (od, ini, fin, motivo))
    return 201, r["id_bloqueo"]


def bloqueos_eliminar(cur, q, b):
    od = _odontologo(cur, q)
    idb = _int(q.get("id_bloqueo"), "id_bloqueo")
    cur.execute("DELETE FROM bloqueos_agenda WHERE id_bloqueo = %s AND id_odontologo = %s", (idb, od))
    if cur.rowcount == 0:
        raise ApiError(404, "Bloqueo no encontrado")
    return 200, "Bloqueo eliminado"


# ============================================================
#  HIGIENE ORAL (OHI-S)
# ============================================================
def _clasificar(ohis):
    if ohis <= 1.2:
        return "Buena"
    if ohis <= 3.0:
        return "Regular"
    return "Mala"


def higiene_listar(cur, q, b):
    od = _odontologo(cur, q)
    idp = _int(q.get("id_paciente"), "id_paciente")
    _atendido(cur, od, idp)
    evals = _filas(cur, """SELECT id_indice, fecha_evaluacion, observaciones, di_s, ci_s, ohi_s, clasificacion
                           FROM indices_higiene WHERE id_odontologo = %s AND id_paciente = %s
                           ORDER BY fecha_evaluacion DESC, id_indice DESC""", (od, idp))
    for e in evals:
        e["piezas"] = _filas(cur, "SELECT pieza, residuos, calculo FROM indice_higiene_piezas WHERE id_indice = %s ORDER BY pieza",
                             (e["id_indice"],))
    return 200, evals


def higiene_crear(cur, q, b):
    od = _odontologo(cur, b)
    idp = _int(b.get("id_paciente"), "id_paciente")
    fecha = _fecha(b.get("fecha_evaluacion"), "fecha_evaluacion")
    obs = _texto(b.get("observaciones"), "observaciones", 500, requerido=False)
    piezas = b.get("piezas")
    if not isinstance(piezas, list) or len(piezas) < 2:
        raise ApiError(400, "Se requieren al menos 2 piezas")
    vistas, datos = set(), []
    for i, p in enumerate(piezas, 1):
        if not isinstance(p, dict):
            raise ApiError(400, f"Pieza #{i} inválida")
        num = _int(p.get("pieza"), f"piezas[{i}].pieza", 0)
        if num not in PIEZAS_OHIS:
            raise ApiError(400, "Piezas válidas: " + ", ".join(map(str, PIEZAS_OHIS)))
        if num in vistas:
            raise ApiError(400, f"Pieza {num} repetida")
        vistas.add(num)
        datos.append((num, _int(p.get("residuos"), f"piezas[{i}].residuos", 0, 3),
                      _int(p.get("calculo"), f"piezas[{i}].calculo", 0, 3)))
    _atendido(cur, od, idp)
    n = len(datos)
    di = round(sum(d[1] for d in datos) / n, 2)
    ci = round(sum(d[2] for d in datos) / n, 2)
    ohis = round(di + ci, 2)
    clase = _clasificar(ohis)
    idi = _una(cur, """INSERT INTO indices_higiene (id_odontologo, id_paciente, fecha_evaluacion, observaciones, di_s, ci_s, ohi_s, clasificacion)
                       VALUES (%s, %s, %s, %s, %s, %s, %s, %s) RETURNING id_indice""",
               (od, idp, fecha, obs, di, ci, ohis, clase))["id_indice"]
    for num, r, c in datos:
        cur.execute("INSERT INTO indice_higiene_piezas (id_indice, pieza, residuos, calculo) VALUES (%s, %s, %s, %s)", (idi, num, r, c))
    return 201, {"id_indice": idi, "di_s": di, "ci_s": ci, "ohi_s": ohis, "clasificacion": clase}


def higiene_eliminar(cur, q, b):
    od = _odontologo(cur, q)
    idi = _int(q.get("id_indice"), "id_indice")
    cur.execute("DELETE FROM indices_higiene WHERE id_indice = %s AND id_odontologo = %s", (idi, od))
    if cur.rowcount == 0:
        raise ApiError(404, "Evaluación no encontrada")
    return 200, "Evaluación eliminada"


# ============================================================
#  Enrutamiento
# ============================================================
RUTAS = {
    ("GET", "/pacientes"): pacientes_listar,
    ("GET", "/pacientes/detalle"): pacientes_detalle,
    ("POST", "/pacientes"): pacientes_crear,
    ("PUT", "/pacientes"): pacientes_actualizar,
    ("DELETE", "/pacientes"): pacientes_eliminar,
    ("GET", "/citas"): citas_listar,
    ("POST", "/citas"): citas_crear,
    ("PUT", "/citas"): citas_actualizar,
    ("PATCH", "/citas"): citas_estado,
    ("DELETE", "/citas"): citas_eliminar,
    ("GET", "/agenda"): agenda_consultar,
    ("GET", "/agenda/disponibilidad"): agenda_disponibilidad,
    ("PUT", "/agenda/horarios"): horarios_reemplazar,
    ("POST", "/agenda/bloqueos"): bloqueos_crear,
    ("DELETE", "/agenda/bloqueos"): bloqueos_eliminar,
    ("GET", "/higiene"): higiene_listar,
    ("POST", "/higiene"): higiene_crear,
    ("DELETE", "/higiene"): higiene_eliminar,
}


def _parsear(event):
    """Devuelve (metodo, ruta sin prefijo, query, body). Soporta payload v2 (HTTP API) y v1."""
    http = (event.get("requestContext") or {}).get("http") or {}
    metodo = (http.get("method") or event.get("httpMethod") or "GET").upper()
    ruta = event.get("rawPath") or event.get("path") or "/"
    if PREFIJO and (ruta == PREFIJO or ruta.startswith(PREFIJO + "/")):
        ruta = ruta[len(PREFIJO):]
    ruta = "/" + ruta.strip("/")
    query = event.get("queryStringParameters") or {}

    body = {}
    raw = event.get("body")
    if raw:
        if event.get("isBase64Encoded"):
            raw = base64.b64decode(raw).decode("utf-8")
        try:
            body = json.loads(raw)
        except ValueError:
            raise ApiError(400, "El cuerpo no es JSON válido")
        if not isinstance(body, dict):
            raise ApiError(400, "El cuerpo debe ser un objeto JSON")
    return metodo, ruta, query, body


def _ejecutar(fn, q, b):
    conn = _conectar()
    cur = conn.cursor()
    try:
        res = fn(cur, q, b)
        conn.commit()
        return res
    except BaseException:
        try:
            conn.rollback()
        except Exception:
            pass
        raise
    finally:
        try:
            cur.close()
        except Exception:
            pass


def lambda_handler(event, context):
    try:
        metodo, ruta, q, b = _parsear(event)
        if metodo == "OPTIONS":
            return _resp(204, "")
        fn = RUTAS.get((metodo, ruta))
        if fn is None:
            if any(r == ruta for _, r in RUTAS):
                raise ApiError(405, f"Método {metodo} no permitido en {ruta}")
            raise ApiError(404, f"Ruta no encontrada: {metodo} {ruta}")
        try:
            status, data = _ejecutar(fn, q, b)
        except (pg.InterfaceError, OSError):
            # conexión caducada mientras la Lambda estaba congelada: reconecta y reintenta una vez
            _reset()
            status, data = _ejecutar(fn, q, b)
        return _resp(status, data, texto=False)

    except ApiError as e:
        return _resp(e.status, e.msg, texto=True)
    except pg.DatabaseError as e:
        codigo, msg = _codigo_pg(e)
        print("DB error:", codigo, msg)
        if codigo == "23505":
            return _resp(409, "Registro duplicado", texto=True)
        if codigo == "23503":
            return _resp(409, "Operación bloqueada por registros relacionados", texto=True)
        if codigo in ("23502", "23514", "22P02", "22007", "22008"):
            return _resp(400, "Datos inválidos", texto=True)
        _reset()
        return _resp(500, "Error de base de datos", texto=True)
    except Exception:
        print(traceback.format_exc())
        _reset()
        return _resp(500, "Error interno del servidor", texto=True)

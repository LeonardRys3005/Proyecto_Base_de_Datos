"""Aplicación web del despacho (Flask). Se conecta con el rol despacho_app (mínimo privilegio):
lee tablas y vistas y escribe SOLO llamando a los procedimientos registrar_asunto,
registrar_actuacion y cerrar_asunto. Protegida con usuario y contraseña (HTTP Basic)
porque está pensada para exponerse con ngrok."""
import datetime as dt
import hmac
import os
import secrets
from contextlib import contextmanager

import psycopg2
import psycopg2.extras
from flask import (Flask, Response, abort, flash, redirect, render_template, request,
                   session, url_for)

app = Flask(__name__)
app.secret_key = os.environ.get("SECRET_KEY") or secrets.token_hex(32)
WEB_USER = os.environ.get("WEB_USER", "despacho")
WEB_PASSWORD = os.environ.get("WEB_PASSWORD", "")
PAGINA = 20
HOY = dt.date(2026, 12, 11)  # fecha de corte de los datos de ejemplo


@contextmanager
def conexion():
    con = psycopg2.connect(
        host=os.environ.get("PGHOST", "localhost"), port=os.environ.get("PGPORT", "5432"),
        dbname=os.environ.get("DB_NAME", "despacho"),
        user=os.environ.get("APP_DB_USER", "despacho_app"), password=os.environ["APP_DB_PASSWORD"],
        cursor_factory=psycopg2.extras.RealDictCursor, connect_timeout=5)
    try:
        yield con
        con.commit()
    except Exception:
        con.rollback()
        raise
    finally:
        con.close()


def consulta(sql, params=()):
    with conexion() as con, con.cursor() as cur:
        cur.execute(sql, params)
        return cur.fetchall()


# ---------------------------------------------------------------- seguridad
@app.before_request
def autenticar():
    if request.endpoint == "salud":
        return None
    if not WEB_PASSWORD:
        return Response("Define WEB_PASSWORD para arrancar la aplicación.", 503)
    a = request.authorization
    ok = (a is not None and hmac.compare_digest(a.username or "", WEB_USER)
          and hmac.compare_digest(a.password or "", WEB_PASSWORD))
    if not ok:
        return Response("Se requiere autenticación.", 401, {"WWW-Authenticate": 'Basic realm="Despacho"'})
    if request.method == "POST":
        esperado = session.get("csrf")
        if not esperado or not hmac.compare_digest(esperado, request.form.get("csrf", "")):
            abort(400, "Token CSRF inválido")
    return None


@app.after_request
def cabeceras(resp):
    resp.headers["X-Content-Type-Options"] = "nosniff"
    resp.headers["X-Frame-Options"] = "DENY"
    resp.headers["Content-Security-Policy"] = "default-src 'self'; style-src 'self'"
    return resp


@app.context_processor
def inyectar():
    if "csrf" not in session:
        session["csrf"] = secrets.token_hex(16)
    return {"csrf": session["csrf"], "hoy": HOY}


def mensaje_bd(e):
    """Mensaje legible de un error del gestor (el texto que escribieron los procedimientos y CHECK)."""
    texto = (e.diag.message_primary if getattr(e, "diag", None) and e.diag.message_primary else str(e))
    return texto.strip()


# ------------------------------------------------------------------- páginas
@app.route("/salud")
def salud():
    return {"estado": "ok"}


@app.route("/")
def inicio():
    estados = consulta("SELECT estado, COUNT(*) AS n FROM asunto GROUP BY estado ORDER BY n DESC")
    audiencias = consulta("""SELECT fecha, hora, juzgado, num_expediente, abogado, rol
                               FROM v_agenda_audiencias WHERE fecha >= %s ORDER BY fecha, hora LIMIT 8""", (HOY,))
    terminos = consulta("""SELECT num_expediente, juzgado, fecha_vencimiento, situacion
                             FROM v_terminos_pendientes WHERE situacion = 'urgente'
                            ORDER BY fecha_vencimiento LIMIT 8""")
    return render_template("inicio.html", estados=estados, audiencias=audiencias, terminos=terminos)


@app.route("/asuntos")
def asuntos():
    q = request.args.get("q", "").strip()
    estado = request.args.get("estado", "")
    materia = request.args.get("materia", "")
    pagina = max(1, request.args.get("p", 1, type=int))
    filtros, params = ["TRUE"], []
    if q:
        filtros.append("(a.num_expediente ILIKE %s OR j.nombre ILIKE %s)")
        params += [f"%{q}%", f"%{q}%"]
    if estado in ("activo", "suspendido", "concluido", "archivado"):
        filtros.append("a.estado = %s"); params.append(estado)
    if materia in ("civil", "familiar"):
        filtros.append("a.materia = %s"); params.append(materia)
    donde = " AND ".join(filtros)
    total = consulta(f"SELECT COUNT(*) AS n FROM asunto a JOIN juzgado j USING (id_juzgado) WHERE {donde}", params)[0]["n"]
    filas = consulta(f"""SELECT a.id_asunto, a.num_expediente, a.materia, a.estado, a.fecha_inicio,
                                a.total_actuaciones, j.nombre AS juzgado
                           FROM asunto a JOIN juzgado j USING (id_juzgado)
                          WHERE {donde} ORDER BY a.fecha_inicio DESC, a.id_asunto
                          LIMIT %s OFFSET %s""", params + [PAGINA, (pagina - 1) * PAGINA])
    return render_template("asuntos.html", filas=filas, total=total, pagina=pagina,
                           paginas=max(1, -(-total // PAGINA)), q=q, estado=estado, materia=materia)


@app.route("/asuntos/<int:id_asunto>")
def asunto(id_asunto):
    a = consulta("""SELECT a.*, j.nombre AS juzgado, j.alcaldia FROM asunto a JOIN juzgado j USING (id_juzgado)
                     WHERE a.id_asunto = %s""", (id_asunto,))
    if not a:
        abort(404)
    detalle = consulta("""SELECT 'civil' AS tipo, tipo_accion AS detalle, monto_reclamado FROM juicio_civil WHERE id_asunto = %s
                           UNION ALL SELECT 'familiar', tipo_tramite, NULL FROM juicio_familiar WHERE id_asunto = %s""",
                       (id_asunto, id_asunto))
    abogados = consulta("""SELECT ab.nombre, r.nombre_rol FROM participacion p JOIN abogado ab USING (cedula)
                             JOIN rol r USING (id_rol) WHERE p.id_asunto = %s ORDER BY p.id_rol""", (id_asunto,))
    partes = consulta("""SELECT pa.nombre_razon_social AS nombre, i.rol_procesal, i.es_cliente
                           FROM intervencion i JOIN parte pa USING (id_parte) WHERE i.id_asunto = %s
                          ORDER BY i.es_cliente DESC, i.rol_procesal""", (id_asunto,))
    actuaciones = consulta("""SELECT x.no_actuacion, x.fecha, x.tipo, x.descripcion,
                                     (SELECT MIN(t.fecha_vencimiento) FROM termino t
                                       WHERE t.id_asunto = x.id_asunto AND t.no_actuacion = x.no_actuacion AND NOT t.cumplido) AS vence
                                FROM actuacion x WHERE x.id_asunto = %s ORDER BY x.no_actuacion DESC""", (id_asunto,))
    audiencias = consulta("""SELECT fecha, hora, sala, abogado, rol, resultado FROM v_agenda_audiencias
                              WHERE num_expediente = %s AND juzgado = %s ORDER BY fecha, hora""",
                          (a[0]["num_expediente"], a[0]["juzgado"]))
    return render_template("asunto.html", a=a[0], detalle=detalle, abogados=abogados, partes=partes,
                           actuaciones=actuaciones, audiencias=audiencias)


@app.route("/registro", methods=["GET", "POST"])
def registro():
    juzgados = consulta("SELECT id_juzgado, nombre FROM juzgado ORDER BY nombre")
    abogados = consulta("SELECT cedula, nombre FROM abogado ORDER BY nombre")
    if request.method == "POST":
        f = request.form
        materia = f.get("materia", "")
        try:
            with conexion() as con, con.cursor() as cur:
                cur.execute("CALL registrar_asunto(%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,NULL)", (
                    f.get("id_juzgado", type=int),
                    f.get("num_expediente", "").strip(), materia, f.get("tipo", "").strip(),
                    (f.get("monto") or None) if materia == "civil" else None,
                    (f.get("hay_menores") == "on") if materia == "familiar" else None,
                    f.get("cliente", "").strip(), f.get("tipo_persona", ""),
                    f.get("identificador", "").strip().upper(),
                    f.get("representante", "").strip() or None,
                    f.get("rol_procesal", ""), f.get("cedula", ""),
                    f.get("telefono", "").strip() or None))
                nuevo = cur.fetchone()["p_id_asunto"]
            flash(f"Asunto registrado (id {nuevo}).", "ok")
            return redirect(url_for("asunto", id_asunto=nuevo))
        except psycopg2.Error as e:
            flash("No se registró nada: " + mensaje_bd(e), "error")
    return render_template("registro.html", juzgados=juzgados, abogados=abogados, f=request.form)


@app.route("/asuntos/<int:id_asunto>/actuacion", methods=["POST"])
def nueva_actuacion(id_asunto):
    f = request.form
    try:
        with conexion() as con, con.cursor() as cur:
            cur.execute("CALL registrar_actuacion(%s,%s,%s,%s,%s)", (
                id_asunto, f.get("tipo", ""), f.get("fecha") or None,
                f.get("descripcion", "").strip() or None, f.get("dias_termino", type=int)))
        flash("Actuación registrada.", "ok")
    except psycopg2.Error as e:
        flash("No se registró la actuación: " + mensaje_bd(e), "error")
    return redirect(url_for("asunto", id_asunto=id_asunto))


@app.route("/asuntos/<int:id_asunto>/cerrar", methods=["POST"])
def cerrar(id_asunto):
    try:
        with conexion() as con, con.cursor() as cur:
            cur.execute("CALL cerrar_asunto(%s,%s)", (id_asunto, request.form.get("estado_final", "")))
        flash("Asunto cerrado.", "ok")
    except psycopg2.Error as e:
        flash("No se cerró el asunto: " + mensaje_bd(e), "error")
    return redirect(url_for("asunto", id_asunto=id_asunto))


if __name__ == "__main__":
    app.run(host="0.0.0.0", port=int(os.environ.get("PORT", 8000)))
